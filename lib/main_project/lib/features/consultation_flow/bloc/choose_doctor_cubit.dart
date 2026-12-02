import 'package:flutter_bloc/flutter_bloc.dart';

class ChooseDoctorStateData {
  final String filter;
  const ChooseDoctorStateData({this.filter = 'All'});
}

class ChooseDoctorCubit extends Cubit<ChooseDoctorStateData> {
  ChooseDoctorCubit() : super(const ChooseDoctorStateData());
  void setFilter(String value) => emit(ChooseDoctorStateData(filter: value));
}
