import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/doctor_workspace.dart';

class FollowUpStateData {
  final DateTime day;
  final String time, mode;
  final bool remind, busy;
  const FollowUpStateData(
      {required this.day,
      this.time = '12:00',
      this.mode = 'video',
      this.remind = false,
      this.busy = false});
  DateTime get appointment {
    final t = time.split(':');
    return DateTime(
        day.year, day.month, day.day, int.parse(t[0]), int.parse(t[1]));
  }
}

class FollowUpCubit extends Cubit<FollowUpStateData> {
  final DateTime base;
  FollowUpCubit() : this._(DoctorWorkspace.visitDate ?? DateTime.now());
  FollowUpCubit._(this.base)
      : super(FollowUpStateData(
            day: DateTime(base.year, base.month, base.day + 1)));
  List<DateTime> get days => List.generate(
      7, (i) => DateTime(base.year, base.month, base.day + i + 1));
  void update(
          {DateTime? day,
          String? time,
          String? mode,
          bool? remind,
          bool? busy}) =>
      emit(FollowUpStateData(
          day: day ?? state.day,
          time: time ?? state.time,
          mode: mode ?? state.mode,
          remind: remind ?? state.remind,
          busy: busy ?? state.busy));
}
