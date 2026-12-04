import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'medical_store.dart';

class AppointmentsRepo {
  static final _db = FirebaseFirestore.instance;

  static String slotKey(String doctorId, DateTime t) {
    String p(int n) => n.toString().padLeft(2, '0');
    return '${doctorId}_${t.year}${p(t.month)}${p(t.day)}_${p(t.hour)}${p(t.minute)}';
  }

  static Future<String?> book({
    required String doctorUid,
    required String doctorName,
    required String specialty,
    required DateTime startAt,
    required String type,
    String reason = '',
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final patientName = MedicalStore.instance.patientName;
    final slot = _db.doc('bookedSlots/${slotKey(doctorUid, startAt)}');
    final appt = _db.collection('appointments').doc();
    final consent = _db.doc('patient_consents/${uid}_$doctorUid');
    try {
      await _db.runTransaction((tx) async {
        if ((await tx.get(slot)).exists) throw StateError('slot_taken');
        tx.set(slot, {
          'doctorId': doctorUid,
          'startAt': Timestamp.fromDate(startAt),
          'appointmentId': appt.id,
        });
        tx.set(appt, {
          'patientId': uid,
          'patientName': patientName,
          'doctorId': doctorUid,
          'doctorName': doctorName,
          'specialty': specialty,
          'startAt': Timestamp.fromDate(startAt),
          'type': type,
          'status': 'upcoming',
          'reason': reason,
          'followUp': false,
          'createdAt': FieldValue.serverTimestamp(),
        });
        tx.set(consent, {
          'patientUid': uid,
          'doctorUid': doctorUid,
          'patientName': patientName,
          'doctorName': doctorName,
          'status': 'active',
          'grantedAt': FieldValue.serverTimestamp(),
          'expiresAt': Timestamp.fromDate(startAt.add(const Duration(days: 7))),
          'revokedAt': null,
        });
      });
      return appt.id;
    } on StateError {
      return null;
    }
  }

  static Future<void> cancel(
      String id, String doctorUid, DateTime startAt) async {
    final b = _db.batch();
    b.update(_db.doc('appointments/$id'), {'status': 'cancelled'});
    b.delete(_db.doc('bookedSlots/${slotKey(doctorUid, startAt)}'));
    await b.commit();
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> forPatient() => _db
      .collection('appointments')
      .where('patientId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
      .snapshots();
}
