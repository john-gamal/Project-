import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/medical_store.dart';

class ConsultationState {
  final String doctor, specialty, initials, price, time, type;
  final MedicalVisit? visit;
  final String? doctorId;
  const ConsultationState({
    this.doctor = 'Dr. Cecily Welsh',
    this.specialty = 'Endocrinology',
    this.initials = 'CW',
    this.price = r'$45',
    this.time = '10:30',
    this.type = 'video',
    this.visit,
    this.doctorId,
  });

  DateTime? get scheduledAt {
    final date = visit?.date;
    if (date == null) return null;
    if (date.contains('T')) return DateTime.tryParse(date);
    final pieces = date.trim().split(RegExp(r'\s+'));
    final day = DateTime.tryParse(pieces.first);
    if (day == null || pieces.length < 2) return null;
    final clock = pieces[1].split(':');
    if (clock.length < 2) return null;
    var hour = int.tryParse(clock[0]);
    final minute = int.tryParse(clock[1]);
    if (hour == null || minute == null || hour > 23 || minute > 59) return null;

    if (hour >= 1 && hour <= 7) hour += 12;
    return DateTime(day.year, day.month, day.day, hour, minute);
  }
}

class ConsultationCubit extends Cubit<ConsultationState> {
  ConsultationCubit() : super(const ConsultationState());

  void select(String doctor, String specialty, String initials, String price,
          {String time = '10:30', String? doctorId}) =>
      emit(ConsultationState(
          doctor: doctor,
          specialty: specialty,
          initials: initials,
          price: price,
          time: time,
          doctorId: doctorId));

  void openVisit(MedicalVisit visit) => emit(ConsultationState(
        doctor: visit.doctor,
        doctorId: visit.doctorId,
        specialty: visit.specialty,
        initials: visit.doctor
            .replaceFirst('Dr. ', '')
            .split(' ')
            .where((x) => x.isNotEmpty)
            .take(2)
            .map((x) => x[0])
            .join()
            .toUpperCase(),
        type: visit.type,
        time: visit.date.contains('T')
            ? visit.date.split('T').last.substring(0, 5)
            : visit.date.contains(' ')
                ? visit.date.split(' ').last
                : '10:30',
        visit: visit,
      ));

  void book(String date, String type) {
    final v = MedicalVisit(state.doctor, state.specialty, date,
        upcoming: true, type: type, doctorId: state.doctorId);
    if (state.visit != null) MedicalStore.instance.removeVisit(state.visit!);
    MedicalStore.instance.addVisit(v);
    emit(ConsultationState(
        doctor: state.doctor,
        specialty: state.specialty,
        initials: state.initials,
        price: state.price,
        time: state.time,
        type: type,
        visit: v,
        doctorId: state.doctorId));
  }

  void cancel() {
    if (state.visit != null) MedicalStore.instance.removeVisit(state.visit!);
    reset();
  }

  void reset() => emit(const ConsultationState());
}
