import 'package:cloud_firestore/cloud_firestore.dart'; // FIREBASE
import 'package:firebase_auth/firebase_auth.dart'; // FIREBASE
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'medical_store.dart';
import 'doctor_workspace.dart';
import '../features/extras/core/emergency_card_store.dart';
import '../features/extras/bloc/assistant_chat_cubit.dart';
import '../features/consultation_flow/bloc/call_media_cubit.dart';
import 'dart:convert';

class AuthService {
  AuthService._();
  static final instance = AuthService._();
  final _secure = const FlutterSecureStorage();
  final _localAuth = LocalAuthentication();
  String? email, role, name;
  DateTime? _doctorDemoReadyAt;
  String? doctorSpecialty;
  String? doctorLicenseNumber;
  String? doctorProofName;
  bool get doctorDemoReady =>
      role == 'doctor' &&
      (_doctorDemoReadyAt == null ||
          !DateTime.now().toUtc().isBefore(_doctorDemoReadyAt!));
  DateTime? get doctorDemoReadyAt => _doctorDemoReadyAt;
  int get doctorWaitSeconds {
    if (role != 'doctor' || _doctorDemoReadyAt == null) return 0;
    final remaining =
        _doctorDemoReadyAt!.difference(DateTime.now().toUtc()).inMilliseconds;
    return remaining <= 0 ? 0 : (remaining / 1000).ceil();
  }

  // FIREBASE: shortcuts to Firebase Auth and Firestore
  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  // FIREBASE: user profile (role, name...) is stored at users/{uid}
  Future<Map<String, dynamic>?> _profile(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    return snap.data();
  }

  // FIREBASE: list accounts of one role from Firestore (used by Choose doctor)

  Future<List<Map<String, dynamic>>> localAccounts(String role) async {
    if (role != 'doctor') return [];
    final q = await _db
        .collection('doctors')
        .where('approved', isEqualTo: true)
        .get();
    return q.docs
        .map((d) => <String, dynamic>{
              'uid': d.id,
              'email': '',
              'name': d['name'],
              'specialty': d['specialty'],
            })
        .toList();
  }

  // Future<List<Map<String, dynamic>>> localAccounts(String role) async {
  //   try {
  //     final q =
  //         await _db.collection('users').where('role', isEqualTo: role).get();
  //     return q.docs
  //         .map((d) => <String, dynamic>{
  //               'email': d.data()['email'],
  //               'name': d.data()['name'],
  //               'specialty': d.data()['specialty']
  //             })
  //         .toList();
  //   } catch (_) {
  //     return []; // e.g. a patient list is not readable by other users
  //   }
  // }

  Future<String?> register(
      {required String email,
      required String password,
      required String name,
      required String role,
      String? specialty,
      String? license,
      String? proofBase64,
      String? proofName}) async {
    final id = email.trim().toLowerCase();
    if (role == 'doctor' &&
        ((license?.trim().isEmpty ?? true) ||
            (specialty?.trim().isEmpty ?? true) ||
            (proofName?.trim().isEmpty ?? true))) {
      return 'Doctors must provide their license number and certificate name.';
    }
    if (role != 'doctor' && role != 'patient') return 'Invalid account role.';

    // FIREBASE: create the account in Firebase Authentication
    UserCredential cred;
    try {
      cred = await _auth.createUserWithEmailAndPassword(
          email: id, password: password);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return 'An account with this email already exists.';
      }
      return e.message ?? 'Could not create the account.';
    }
    // FIRESTORE: خزّني شهادة الدكتور في doctor_licenses/{uid}
    String? licenseDocPath;
    if (role == 'doctor') {
      try {
        final bytes = base64Decode(proofBase64 ?? '');
        if (bytes.isEmpty || bytes.length > 700 * 1024) {
          throw StateError('Certificate must be smaller than 700 KB.');
        }
        licenseDocPath = 'doctor_licenses/${cred.user!.uid}';
        await _db.doc(licenseDocPath).set({
          'name': proofName ?? 'certificate',
          'size': bytes.length,
          'data': Blob(bytes),
          'uploadedAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        await cred.user!.delete(); // ما نسيبش حساب من غير شهادة
        return 'Could not save your certificate: $e';
      }
    }
    // FIREBASE: save the profile in Firestore (users/{uid})
    final profile = {
      'email': id,
      'name': name,
      'role': role,
      'specialty': specialty,
      'license': license,
      'licenseProofName': proofName,
      'licenseProofDoc': licenseDocPath,
      'licenseProofSubmittedAt':
          role == 'doctor' ? FieldValue.serverTimestamp() : null,
      'licenseReviewStatus': role == 'doctor' ? 'pending' : null,
      'licenseReviewStatus': role == 'doctor' ? 'pending_review' : null,
      'doctorDemoReadyAt': role == 'doctor'
          ? DateTime.now()
              .toUtc()
              .add(const Duration(seconds: 60))
              .toIso8601String()
          : null
    };
    try {
      await _db.collection('users').doc(cred.user!.uid).set(profile);
      if (role == 'doctor') {
        await _db.doc('doctors/${cred.user!.uid}').set({
          'name': name,
          'specialty': specialty ?? '',
          'approved': true,
        });
      }
    } catch (e) {
      if (licenseDocPath != null) {
        try {
          await _db.doc(licenseDocPath).delete();
        } catch (_) {}
      }
      await cred.user!.delete();
      return 'Could not save your profile: $e';
    }
    await _start(profile);
    return null;
  }

  Future<bool> signIn(
      String email, String password, String expectedRole) async {
    try {
      // FIREBASE: sign in with Firebase Authentication
      final cred = await _auth.signInWithEmailAndPassword(
          email: email.trim().toLowerCase(), password: password);
      final profile = await _profile(cred.user!.uid);
      if (profile == null || profile['role'] != expectedRole) {
        await _auth.signOut();
        return false;
      }
      await _start(profile);
      return true;
    } on FirebaseAuthException {
      return false;
    }
  }

  // FIREBASE: forgot password email. Returns null on success.
  Future<String?> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim().toLowerCase());
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Could not send the reset email.';
    }
  }

  Future<void> _start(Map<String, dynamic> account) async {
    final email = account['email'] as String;
    final role = account['role'] as String;
    final name = account['name'] as String;
    DoctorWorkspace.selected = null;
    DoctorWorkspace.visitDate = null;
    this.email = email;
    this.role = role;
    this.name = name;

    if (role == 'doctor') {
      doctorSpecialty = account['specialty'] as String?;
      doctorLicenseNumber = account['license'] as String?;
      doctorProofName = account['licenseProofName'] as String?;

      final readyAt = account['doctorDemoReadyAt'];

      _doctorDemoReadyAt = readyAt == null
          ? null
          : DateTime.tryParse(readyAt.toString())?.toUtc();
    } else {
      doctorSpecialty = null;
      doctorLicenseNumber = null;
      doctorProofName = null;
      _doctorDemoReadyAt = null;
    }

    await CallMediaCubit.instance.loadFor(email);

    if (role == 'patient') {
      await MedicalStore.instance.loadFor(
        email,
        name: name,
      );

      await EmergencyCardStore.instance.loadFor(email);
      await AssistantChatCubit.instance.loadFor(email);
    } else {
      EmergencyCardStore.instance.clearSession();
      AssistantChatCubit.instance.clearSession();
    }
  }

  // FIREBASE: Firebase keeps the user signed in; we just reload the profile
  Future<bool> restore() async {
    final user = await _auth.authStateChanges().first;
    if (user == null) return false;
    final profile = await _profile(user.uid);
    if (profile == null) return false;
    await _start(profile);
    return true;
  }

  Future<void> signOut() async {
    DoctorWorkspace.selected = null;
    DoctorWorkspace.visitDate = null;
    email = null;
    role = null;
    name = null;
    _doctorDemoReadyAt = null;
    doctorSpecialty = null;
    doctorLicenseNumber = null;
    doctorProofName = null;
    EmergencyCardStore.instance.clearSession();
    AssistantChatCubit.instance.clearSession();
    await CallMediaCubit.instance.endSession();
    await _auth.signOut(); // FIREBASE
  }

  String biometricError = '';

  Future<bool> get biometricEnabled async {
    final remembered = await _secure.read(key: 'biometric_account');
    return remembered != null && remembered == email;
  }

  Future<bool> authenticateBiometric(
      {bool allowDeviceCredential = false}) async {
    biometricError = '';
    try {
      if (!await _localAuth.isDeviceSupported() ||
          (!allowDeviceCredential && !await _localAuth.canCheckBiometrics)) {
        biometricError = 'This device has no supported biometric sensor. '
            'Use device PIN or password if available.';
        return false;
      }
      final enrolled = await _localAuth.getAvailableBiometrics();
      if (!allowDeviceCredential && enrolled.isEmpty) {
        biometricError = 'No fingerprint/face is enrolled. Add it in device '
            'Settings, then try again.';
        return false;
      }
      final success = await _localAuth.authenticate(
        localizedReason: 'Unlock your CareVault account',
        biometricOnly: !allowDeviceCredential,
        persistAcrossBackgrounding: true,
      );
      if (!success)
        biometricError = 'Authentication cancelled or not recognized.';
      return success;
    } on LocalAuthException catch (e) {
      biometricError = switch (e.code) {
        LocalAuthExceptionCode.noBiometricsEnrolled =>
          'No biometrics enrolled. Add a fingerprint or face in phone Settings.',
        LocalAuthExceptionCode.noBiometricHardware =>
          'This device has no supported biometric sensor.',
        LocalAuthExceptionCode.noCredentialsSet =>
          'Set a device screen lock and enroll biometrics first.',
        LocalAuthExceptionCode.temporaryLockout ||
        LocalAuthExceptionCode.biometricLockout =>
          'Biometrics temporarily locked. Unlock your phone with its PIN first.',
        LocalAuthExceptionCode.userCanceled => 'Authentication cancelled.',
        _ => 'Biometric authentication failed: ${e.description}',
      };
      return false;
    } catch (e) {
      biometricError = 'Biometric authentication error: $e';
      return false;
    }
  }

  Future<bool> enableBiometrics() async {
    if (email == null) {
      biometricError = 'Sign in with your password before enabling biometrics.';
      return false;
    }
    final verified = await authenticateBiometric();
    if (verified) {
      await _secure.write(key: 'biometric_account', value: email!);
      await _secure.delete(key: 'biometric_enabled');
    }
    return verified;
  }

  Future<void> disableBiometrics() async {
    final remembered = await _secure.read(key: 'biometric_account');
    if (remembered == email) await _secure.delete(key: 'biometric_account');
    await _secure.delete(key: 'biometric_enabled');
  }

  Future<bool> biometricSignIn(String expectedRole) async {
    final remembered = await _secure.read(key: 'biometric_account');
    if (remembered == null) {
      biometricError =
          'Enable biometric unlock from Profile after password sign in.';
      return false;
    }
    // FIREBASE: biometrics unlock the Firebase session that is still signed in
    final user = _auth.currentUser;
    final profile = user == null ? null : await _profile(user.uid);
    if (profile == null ||
        profile['role'] != expectedRole ||
        profile['email'] != remembered) {
      biometricError = 'Please sign in with your password first.';
      return false;
    }
    if (!await authenticateBiometric()) return false;
    await _start(profile);
    return true;
  }
}
