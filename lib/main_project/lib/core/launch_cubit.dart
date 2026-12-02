import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/auth_cubit.dart';
import '../data/auth_service.dart';

enum LaunchDestination {
  loading,
  welcome,
  quickUnlock,
  doctor,
  doctorWaiting,
  patient
}

class LaunchCubit extends Cubit<LaunchDestination> {
  LaunchCubit(
    this._auth, {
    this.minimumSplashDuration = const Duration(seconds: 4),
  }) : super(LaunchDestination.loading);

  final AuthCubit _auth;
  final Duration minimumSplashDuration;

  Future<void> initialize() async {
    final watch = Stopwatch()..start();
    var destination = LaunchDestination.welcome;

    try {
      final restored = await _auth.restore();
      if (restored) {
        destination = LaunchDestination.quickUnlock;
      }
    } catch (_) {
      destination = LaunchDestination.welcome;
    }

    watch.stop();
    final remaining = minimumSplashDuration - watch.elapsed;
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
    if (!isClosed) {
      emit(destination);
    }
  }
}
