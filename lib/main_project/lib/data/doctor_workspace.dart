import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';
import 'medical_store.dart';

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
  final DoctorPatient patient;
  final DateTime at;
  final String mode;
  final bool followUp;
  const DoctorAppointment(this.patient, this.at, this.mode,
      {this.followUp = false});
}

class DoctorWorkspace {
  static DoctorPatient? selected;
  static DateTime? visitDate;
  static bool matches(MedicalVisit v) {
    final auth = AuthService.instance;
    return auth.email != null && v.doctorId == auth.email;
  }

  static Future<List<DoctorPatient>> patients() async {
    final prefs = await SharedPreferences.getInstance();
    final result = <DoctorPatient>[];
    for (final account in await AuthService.instance.localAccounts('patient')) {
      final id = account['email'] as String;
      final raw = prefs.getString('medical_$id');
      if (raw == null) continue;
      final record = Map<String, dynamic>.from(jsonDecode(raw));
      final visits = (record['visits'] as List? ?? [])
          .map((v) => MedicalVisit.fromJson(Map<String, dynamic>.from(v)));
      if (visits.any(matches))
        result.add(DoctorPatient(id,
            record['name'] as String? ?? account['name'] as String, record));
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

  static Future<List<DoctorAppointment>> schedule() async {
    final result = <DoctorAppointment>[];
    for (final p in await patients()) {
      for (final raw in p.record['visits'] as List? ?? []) {
        final v = MedicalVisit.fromJson(Map<String, dynamic>.from(raw));
        final at = parse(v.date);
        if (matches(v) && v.upcoming && at != null)
          result.add(DoctorAppointment(p, at, v.type, followUp: v.followUp));
      }
    }
    final now = DateTime.now();
    result.removeWhere((a) => a.at.isBefore(now));
    result.sort((a, b) => a.at.compareTo(b.at));
    return result;
  }

  static void select(DoctorPatient p, {DateTime? at}) {
    selected = p;
    visitDate = at;
  }

  static Future<void> followUp(DateTime at, String mode) async {
    final p = selected;
    final auth = AuthService.instance;
    if (p == null || auth.email == null)
      throw StateError('Select a patient first');
    final prefs = await SharedPreferences.getInstance();
    final key = 'medical_${p.id}';
    final data = Map<String, dynamic>.from(jsonDecode(prefs.getString(key)!));
    final visits = List<dynamic>.from(data['visits'] ?? []);
    visits.add(MedicalVisit(auth.name ?? 'Doctor', auth.doctorSpecialty ?? '',
            at.toIso8601String(),
            upcoming: true, type: mode, doctorId: auth.email, followUp: true)
        .toJson());
    data['visits'] = visits;
    await prefs.setString(key, jsonEncode(data));
  }
}
