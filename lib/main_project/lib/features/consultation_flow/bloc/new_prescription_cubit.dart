import 'package:flutter_bloc/flutter_bloc.dart';

class NewPrescriptionStateData {
  final String medicine, dose, frequency, duration;
  const NewPrescriptionStateData(
      {this.medicine = '',
      this.dose = '',
      this.frequency = '',
      this.duration = ''});
}

class NewPrescriptionCubit extends Cubit<NewPrescriptionStateData> {
  NewPrescriptionCubit() : super(const NewPrescriptionStateData());
  void update(
          {String? medicine,
          String? dose,
          String? frequency,
          String? duration}) =>
      emit(NewPrescriptionStateData(
          medicine: medicine ?? state.medicine,
          dose: dose ?? state.dose,
          frequency: frequency ?? state.frequency,
          duration: duration ?? state.duration));
}
