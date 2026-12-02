import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/auth_service.dart';

class DoctorAccessState {
  const DoctorAccessState({required this.secondsRemaining});
  final int secondsRemaining;
  bool get canEnterDemoWorkspace => secondsRemaining == 0;
}

class DoctorAccessCubit extends Cubit<DoctorAccessState> {
  DoctorAccessCubit(this._auth)
      : super(DoctorAccessState(secondsRemaining: _auth.doctorWaitSeconds));

  final AuthService _auth;
  Timer? _timer;

  void start() {
    _timer?.cancel();
    if (state.canEnterDemoWorkspace) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isClosed) return;
      final remaining = _auth.doctorWaitSeconds;
      emit(DoctorAccessState(secondsRemaining: remaining));
      if (remaining == 0) _timer?.cancel();
    });
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await super.close();
  }
}
