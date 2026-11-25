import 'package:flutter_bloc/flutter_bloc.dart';

class FollowUpStateData {
  final String range;
  final int day;
  final String time;
  final String mode;
  final bool remind;
  const FollowUpStateData({this.range = 'In 2 weeks', this.day = 11, this.time = '10:30', this.mode = 'video', this.remind = true});
}
class FollowUpCubit extends Cubit<FollowUpStateData> {
  FollowUpCubit() : super(const FollowUpStateData());
  void setRange(String value) => emit(FollowUpStateData(range: value, day: state.day, time: state.time, mode: state.mode, remind: state.remind));
  void setDay(int value) => emit(FollowUpStateData(range: state.range, day: value, time: state.time, mode: state.mode, remind: state.remind));
  void setTime(String value) => emit(FollowUpStateData(range: state.range, day: state.day, time: value, mode: state.mode, remind: state.remind));
  void setMode(String value) => emit(FollowUpStateData(range: state.range, day: state.day, time: state.time, mode: value, remind: state.remind));
  void setRemind(bool value) => emit(FollowUpStateData(range: state.range, day: state.day, time: state.time, mode: state.mode, remind: value));
}
