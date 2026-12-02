import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

class WaitingRoomStateData {
  final Duration remaining;
  final bool scheduled;
  const WaitingRoomStateData(
      {this.remaining = Duration.zero, this.scheduled = false});
}

class WaitingRoomCubit extends Cubit<WaitingRoomStateData> {
  WaitingRoomCubit() : super(const WaitingRoomStateData());
  Timer? _timer;

  void start(DateTime? visitTime) {
    _timer?.cancel();
    if (visitTime == null) {
      emit(const WaitingRoomStateData());
      return;
    }
    void tick() {
      final duration = visitTime.difference(DateTime.now());
      emit(WaitingRoomStateData(
        remaining: duration.isNegative ? Duration.zero : duration,
        scheduled: true,
      ));
    }

    tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await super.close();
  }
}
