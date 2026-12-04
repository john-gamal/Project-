import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DoctorConsentService {
  DoctorConsentService._();

  static final instance = DoctorConsentService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _consents =>
      _db.collection('patient_consents');

  String get _patientUid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Patient is not logged in');
    }
    return uid;
  }

  // Patient explicitly grants a doctor access for 7 days.
  Future<void> grantAccess({
    required String doctorUid,
    required String doctorName,
  }) async {
    final patientUid = _patientUid;

    if (doctorUid.isEmpty || doctorUid == patientUid) {
      throw ArgumentError('Invalid doctor account');
    }

    final doctor = await _db.collection('doctors').doc(doctorUid).get();
    if (!doctor.exists) throw StateError('Doctor account not found');

    if (!doctor.exists || doctor.data()?['role'] != 'doctor') {
      throw StateError('Doctor account not found');
    }

    final patient = await _db.collection('patients').doc(patientUid).get();

    final consentId = '${patientUid}_$doctorUid';

    await _consents.doc(consentId).set({
      'patientUid': patientUid,
      'doctorUid': doctorUid,
      'patientName': patient.data()?['name'] ?? 'Patient',
      'doctorName': doctorName,
      'status': 'active',
      'grantedAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(
        DateTime.now().add(const Duration(days: 7)),
      ),
      'revokedAt': null,
    });
  }

  // Patient revokes the doctor's access.
  Future<void> revokeAccess(String doctorUid) async {
    final patientUid = _patientUid;
    final consentId = '${patientUid}_$doctorUid';

    await _consents.doc(consentId).update({
      'status': 'revoked',
      'revokedAt': FieldValue.serverTimestamp(),
    });
  }

  // Check whether the current doctor has valid patient consent.
  Future<bool> hasAccess(String patientUid) async {
    final doctorUid = _auth.currentUser?.uid;

    if (doctorUid == null) return false;

    final consentId = '${patientUid}_$doctorUid';
    final snap = await _consents.doc(consentId).get();

    if (!snap.exists) return false;

    final data = snap.data()!;

    if (data['status'] != 'active') return false;

    final expiresAt = data['expiresAt'] as Timestamp?;

    return expiresAt != null && expiresAt.toDate().isAfter(DateTime.now());
  }
}
