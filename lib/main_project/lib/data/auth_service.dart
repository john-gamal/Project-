import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'medical_store.dart';

/// On-device prototype auth only. Production apps require a verified backend,
/// proper password KDF, server-side roles and encrypted clinical record storage.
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
    if(role=='patient')await MedicalStore.instance.loadFor(email,name:name);
  }
  Future<bool> restore() async {
    final id=await _secure.read(key:'active_user');if(id==null)return false;
    final account=await _account(id);if(account==null)return false;
    await _start(id,account['role'],account['name']);return true;
  }
  Future<void> signOut() async {email=null;role=null;name=null;await _secure.delete(key:'active_user');}
  Future<bool> get biometricEnabled async => (await _secure.read(key:'biometric_enabled'))=='true';
  Future<bool> authenticateBiometric() async {
    try {if(!await _localAuth.isDeviceSupported()||!await _localAuth.canCheckBiometrics)return false;
      return await _localAuth.authenticate(localizedReason:'Unlock your MediCore account',biometricOnly:true,persistAcrossBackgrounding:true);
    }catch(_){return false;}
  }
  Future<bool> enableBiometrics() async {final passed=await authenticateBiometric();if(passed)await _secure.write(key:'biometric_enabled',value:'true');return passed;}
  Future<void> disableBiometrics()=>_secure.delete(key:'biometric_enabled');
}
