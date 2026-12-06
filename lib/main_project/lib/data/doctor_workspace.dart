import 'dart:convert';
import 'package:project/data/appointments_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';
import 'medical_store.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DoctorPatient {
  final String id, name;
  final Map<String, dynamic> record;
  const DoctorPatient(this.id, this.name, this.record);
  String get initials => name
      .split(RegExp(r'\s+'))
      .where((s) => s.isNotEmpty)
      .take(2)
      .map((s) => s[0].toUpperCase())
      .join();
  List<String> strings(String key) => List<String>.from(record[key] ?? []);
}

class DoctorAppointment {
  final String id, patientId, patientName, mode;
  final DateTime at;
  final bool followUp;
  const DoctorAppointment(
      this.id, this.patientId, this.patientName, this.at, this.mode,
      {this.followUp = false});
  String get initials => patientName
      .split(RegExp(r'\s+'))
      .where((s) => s.isNotEmpty)
      .take(2)
      .map((s) => s[0].toUpperCase())
      .join();
}

class DoctorWorkspace {
  static DoctorPatient? selected;
  static DateTime? visitDate;
  static String? appointmentId;
  static Map<String, String> draft = {};
  static final _db = FirebaseFirestore.instance;

  static String? get _uid {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  static Future<List<DoctorPatient>> patients() async {
    final doctorUid = FirebaseAuth.instance.currentUser?.uid;

    if (doctorUid == null) return <DoctorPatient>[];

    final consentSnapshot = await FirebaseFirestore.instance
        .collection('patient_consents')
        .where('doctorUid', isEqualTo: doctorUid)
        .where('status', isEqualTo: 'active')
        .get();

    final result = <DoctorPatient>[];

    for (final consent in consentSnapshot.docs) {
      final data = consent.data();
      final patientUid = data['patientUid'] as String?;

      if (patientUid == null) continue;

      final expiresAt = data['expiresAt'] as Timestamp?;

      if (expiresAt == null || !expiresAt.toDate().isAfter(DateTime.now())) {
        continue;
      }

      final patientSnapshot = await FirebaseFirestore.instance
          .collection('patients')
          .doc(patientUid)
          .get();

      if (!patientSnapshot.exists) continue;

      final record = patientSnapshot.data()!;

      result.add(
        DoctorPatient(
          patientUid,
          record['name']?.toString() ?? 'Patient',
          record,
        ),
      );
    }

    result.sort((a, b) => a.name.compareTo(b.name));

    return result;
  }

  static DateTime? parse(String value) {
    final parts = value.split(' ');
    if (parts.length == 2 && parts[1].contains(':')) {
      final time = parts[1].split(':');
      var h = int.tryParse(time[0]);
      if (h != null && h >= 1 && h <= 7) h += 12;
      if (h != null)
        return DateTime.tryParse(
            '${parts[0]} ${h.toString().padLeft(2, '0')}:${time[1]}');
    }
    return DateTime.tryParse(value);
  }

  static Future<DoctorPatient> loadPatient(
      String id, String fallbackName) async {
    try {
      final s = await _db.doc('patients/$id').get();
      return DoctorPatient(
          id, (s.data()?['name'] as String?) ?? fallbackName, s.data() ?? {});
    } on FirebaseException {
      return DoctorPatient(id, fallbackName, const {}); // مفيش موافقة
    }
  }

  static Future<List<DoctorAppointment>> schedule() async {
    final uid = _uid;

    if (uid == null) {
      return <DoctorAppointment>[];
    }

    final q = await _db
        .collection('appointments')
        .where('doctorId', isEqualTo: uid)
        .get();

    final cutoff = DateTime.now().subtract(
      const Duration(hours: 1),
    );

    final list = <DoctorAppointment>[];

    for (final d in q.docs) {
      final m = d.data();
      final at = (m['startAt'] as Timestamp).toDate();

      if (m['status'] != 'upcoming' || at.isBefore(cutoff)) {
        continue;
      }

      list.add(
        DoctorAppointment(
          d.id,
          m['patientId'],
          m['patientName'] ?? 'Patient',
          at,
          m['type'] ?? 'video',
          followUp: m['followUp'] == true,
        ),
      );
    }

    return list..sort((a, b) => a.at.compareTo(b.at));
  }

  static void select(DoctorPatient p, {DateTime? at, String? appointmentId}) {
    selected = p;
    visitDate = at;
    DoctorWorkspace.appointmentId = appointmentId;
    draft = {};
  }

  static Future<String?> nextAppointmentId(String patientId) async {
    final uid = _uid;

    if (uid == null) return null;

    final q = await _db
        .collection('appointments')
        .where('doctorId', isEqualTo: uid)
        .where('patientId', isEqualTo: patientId)
        .get();

    final l = q.docs.where((d) => d['status'] == 'upcoming').toList()
      ..sort(
        (a, b) =>
            (a['startAt'] as Timestamp).compareTo(b['startAt'] as Timestamp),
      );

    return l.isEmpty ? null : l.first.id;
  }

  static Future<void> markInProgress(String id) =>
      _db.doc('appointments/$id').update({'status': 'in_progress'});

  static Future<void> saveReport(Map<String, dynamic> rx) async {
    final id = appointmentId;
    if (id == null) throw StateError('No appointment selected');
    await _db.doc('appointments/$id').update({
      'status': 'completed',
      'report': {
        'chiefComplaint': draft['chief'] ?? '',
        'diagnosis': draft['diagnosis'] ?? '',
        'notes': draft['notes'] ?? '',
        'prescription': rx,
        'doctorName': AuthService.instance.name,
        'signedAt': FieldValue.serverTimestamp(),
      },
    });
  }

  static Future<void> followUp(DateTime at, String mode) async {
    final uid = _uid;

    if (uid == null) {
      throw StateError(
        'Your session has expired. Please sign in again.',
      );
    }

    final p = selected;

    if (p == null) {
      throw StateError('Select a patient first');
    }

    final auth = AuthService.instance;
    final ref = _db.collection('appointments').doc();

    final slot = _db.doc(
      'bookedSlots/${AppointmentsRepo.slotKey(uid, at)}',
    );

    await _db.runTransaction((tx) async {
      if ((await tx.get(slot)).exists) {
        throw StateError('That time is already booked');
      }

      tx.set(slot, {
        'doctorId': uid,
        'startAt': Timestamp.fromDate(at),
        'appointmentId': ref.id,
      });

      tx.set(ref, {
        'patientId': p.id,
        'patientName': p.name,
        'doctorId': uid,
        'doctorName': auth.name,
        'specialty': auth.doctorSpecialty ?? '',
        'startAt': Timestamp.fromDate(at),
        'type': mode,
        'status': 'upcoming',
        'followUp': true,
        'reason': 'Follow-up',
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
