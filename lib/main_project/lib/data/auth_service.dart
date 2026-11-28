import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'medical_store.dart';
import '../features/extras/core/emergency_card_store.dart';
import '../features/extras/bloc/assistant_chat_cubit.dart';
import '../features/consultation_flow/bloc/call_media_cubit.dart';



class AuthService {
  AuthService._();static final instance=AuthService._();
  final _secure=const FlutterSecureStorage();
  final _localAuth=LocalAuthentication();
  String? email,role,name;
  Future<Map<String,dynamic>?> _account(String email) async {
    final json=await _secure.read(key:'account_${email.trim().toLowerCase()}');
    return json==null?null:Map<String,dynamic>.from(jsonDecode(json));
  }
  String _hash(String password,String salt)=>sha256.convert(utf8.encode('$salt:$password')).toString();
  Future<String?> register({required String email,required String password,required String name,required String role, String? specialty,String? license}) async {
    final id=email.trim().toLowerCase();
    if(await _account(id)!=null)return 'An account with this email already exists.';
    final rand=Random.secure();final salt=List.generate(24,(_)=>rand.nextInt(256).toRadixString(16).padLeft(2,'0')).join();
    await _secure.write(key:'account_$id',value:jsonEncode({'email':id,'name':name,'role':role,'salt':salt,'hash':_hash(password,salt),'specialty':specialty,'license':license}));
    await _start(id,role,name);return null;
  }
  Future<bool> signIn(String email,String password,String expectedRole) async {
    final account=await _account(email);if(account==null||account['role']!=expectedRole||account['hash']!=_hash(password,account['salt']))return false;
    await _start(account['email'],account['role'],account['name']);return true;
  }
  Future<void> _start(String email,String role,String name) async {
    this.email=email;this.role=role;this.name=name;
    await _secure.write(key:'active_user',value:email);
    await CallMediaCubit.instance.loadFor(email);
    if(role=='patient'){
      await MedicalStore.instance.loadFor(email,name:name);
      await EmergencyCardStore.instance.loadFor(email);
      await AssistantChatCubit.instance.loadFor(email);
    } else {
      EmergencyCardStore.instance.clearSession();
      AssistantChatCubit.instance.clearSession();
    }
  }
  Future<bool> restore() async {
    final id=await _secure.read(key:'active_user');if(id==null)return false;
    final account=await _account(id);if(account==null)return false;
    await _start(id,account['role'],account['name']);return true;
  }
  Future<void> signOut() async {
    email=null;role=null;name=null;
    EmergencyCardStore.instance.clearSession();
    AssistantChatCubit.instance.clearSession();
    await CallMediaCubit.instance.endSession();
    await _secure.delete(key:'active_user');
  }
  String biometricError = '';



  Future<bool> get biometricEnabled async {
    final remembered = await _secure.read(key: 'biometric_account');
    return remembered != null && remembered == email;
  }

  Future<bool> authenticateBiometric() async {
    biometricError = '';
    try {
      if (!await _localAuth.isDeviceSupported() ||
          !await _localAuth.canCheckBiometrics) {
        biometricError = 'This device has no supported biometric sensor. '
            'Use password sign in.';
        return false;
      }
      final enrolled = await _localAuth.getAvailableBiometrics();
      if (enrolled.isEmpty) {
        biometricError = 'No fingerprint/face is enrolled. Add it in device '
            'Settings, then try again.';
        return false;
      }
      final success = await _localAuth.authenticate(
        localizedReason: 'Unlock your MediCore account',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
      if (!success) biometricError = 'Authentication cancelled or not recognized.';
      return success;
    } on LocalAuthException catch (e) {
      biometricError = switch (e.code) {
        LocalAuthExceptionCode.noBiometricsEnrolled =>
          'No biometrics enrolled. Add a fingerprint or face in phone Settings.',
        LocalAuthExceptionCode.noBiometricHardware =>
          'This device has no supported biometric sensor.',
        LocalAuthExceptionCode.noCredentialsSet =>
          'Set a device screen lock and enroll biometrics first.',
        LocalAuthExceptionCode.temporaryLockout || LocalAuthExceptionCode.biometricLockout =>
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
      biometricError = 'Enable biometric unlock from Profile after password sign in.';
      return false;
    }
    final account = await _account(remembered);
    if (account == null || account['role'] != expectedRole) {
      biometricError = 'No saved $expectedRole biometric account. Use password sign in.';
      return false;
    }
    if (!await authenticateBiometric()) return false;
    await _start(account['email'] as String, account['role'] as String,
      account['name'] as String);
    return true;
  }
}
