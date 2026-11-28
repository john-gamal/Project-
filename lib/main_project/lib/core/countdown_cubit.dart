import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

class CountdownCubit extends Cubit<int> {
  CountdownCubit({this.initialSeconds = 30}) : super(initialSeconds) {
    restart();
  }

  final int initialSeconds;
  Timer? _timer;

  void restart() {
    _timer?.cancel();
    emit(initialSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state <= 1) {
        emit(0);
        timer.cancel();
      } else {
        emit(state - 1);
      }
    });
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await super.close();
  }
}
