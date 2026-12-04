import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_service.dart';

class AuthState {
  final String? email;
  final String? name;
  final String? role;
  final bool busy;
  final String? error;
  const AuthState(
      {this.email, this.name, this.role, this.busy = false, this.error});
  bool get authenticated => email != null;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._service) : super(const AuthState());
  final AuthService _service;
  String? get email => state.email;
  String? get role => state.role;
  String? get name => state.name;
  Future<bool> get biometricEnabled => _service.biometricEnabled;

  void _publish() => emit(AuthState(
      email: _service.email, name: _service.name, role: _service.role));

  Future<bool> restore() async {
    emit(const AuthState(busy: true));
    try {
      final ok = await _service.restore();
      _publish();
      return ok;
    } catch (e) {
      emit(AuthState(error: e.toString()));
      return false;
    }
  }

  Future<bool> signIn(
      String email, String password, String expectedRole) async {
    emit(const AuthState(busy: true));
    try {
      final ok = await _service.signIn(email, password, expectedRole);
      if (ok) {
        _publish();
      } else {
        emit(const AuthState(error: 'Invalid credentials or account role'));
      }
      return ok;
    } catch (e) {
      emit(AuthState(error: e.toString()));
      return false;
    }
  }

  Future<String?> register({
    required String email,
    required String password,
    required String name,
    required String role,
    String? specialty,
    String? license,
    String? proofPath,
    String? proofName,
    String? proofBase64,
  }) async {
    emit(const AuthState(busy: true));
    try {
      final error = await _service.register(
          email: email,
          password: password,
          name: name,
          role: role,
          specialty: specialty,
          license: license,
          proofBase64: proofBase64,
          proofName: proofName);
      if (error == null) {
        _publish();
      } else {
        emit(AuthState(error: error));
      }
      return error;
    } catch (e) {
      emit(AuthState(error: e.toString()));
      return e.toString();
    }
  }

  // FIREBASE: send the reset-password email
  Future<String?> sendPasswordReset(String email) =>
      _service.sendPasswordReset(email);

  Future<void> signOut() async {
    await _service.signOut();
    emit(const AuthState());
  }

  Future<bool> authenticateBiometric({bool allowDeviceCredential = false}) =>
      _service.authenticateBiometric(
          allowDeviceCredential: allowDeviceCredential);
  Future<bool> enableBiometrics() => _service.enableBiometrics();
  Future<void> disableBiometrics() => _service.disableBiometrics();
  String get biometricError => _service.biometricError;
  Future<bool> biometricSignIn(String expectedRole) async {
    final ok = await _service.biometricSignIn(expectedRole);
    if (ok) _publish();
    return ok;
  }
}
