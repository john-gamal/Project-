import 'package:flutter_bloc/flutter_bloc.dart';

class NewPrescriptionStateData {
  final bool alternative;
  final bool overridden;
  final String dose;
  final String frequency;
  final String duration;
  const NewPrescriptionStateData({this.alternative = false, this.overridden = false, this.dose = '1 tab', this.frequency = 'Once daily', this.duration = '60 d'});
}
class NewPrescriptionCubit extends Cubit<NewPrescriptionStateData> {
  NewPrescriptionCubit() : super(const NewPrescriptionStateData());
  void setAlternative(bool value) => emit(NewPrescriptionStateData(alternative: value, overridden: state.overridden, dose: state.dose, frequency: state.frequency, duration: state.duration));
  void setOverridden(bool value) => emit(NewPrescriptionStateData(alternative: state.alternative, overridden: value, dose: state.dose, frequency: state.frequency, duration: state.duration));
  void setDose(String value) => emit(NewPrescriptionStateData(alternative: state.alternative, overridden: state.overridden, dose: value, frequency: state.frequency, duration: state.duration));
  void setFrequency(String value) => emit(NewPrescriptionStateData(alternative: state.alternative, overridden: state.overridden, dose: state.dose, frequency: value, duration: state.duration));
  void setDuration(String value) => emit(NewPrescriptionStateData(alternative: state.alternative, overridden: state.overridden, dose: state.dose, frequency: state.frequency, duration: value));
}
