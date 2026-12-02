import 'package:flutter_bloc/flutter_bloc.dart';

class BookVisitStateData {
  final String type;
  final int day;
  final String time;
  const BookVisitStateData(
      {this.type = 'video', this.day = 1, this.time = '10:30'});
}

class BookVisitCubit extends Cubit<BookVisitStateData> {
  BookVisitCubit({String initialTime = '10:30'})
      : super(BookVisitStateData(time: initialTime));
  void setType(String value) =>
      emit(BookVisitStateData(type: value, day: state.day, time: state.time));
  void setDay(int value) =>
      emit(BookVisitStateData(type: state.type, day: value, time: state.time));
  void setTime(String value) =>
      emit(BookVisitStateData(type: state.type, day: state.day, time: value));
}
