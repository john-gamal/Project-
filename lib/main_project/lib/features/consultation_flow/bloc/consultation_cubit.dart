import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/medical_store.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../data/appointments_repo.dart';

class ConsultationState {
  final String doctor, specialty, initials, price, time, type;
  final MedicalVisit? visit;
  final String? doctorId;
  final String? appointmentId;
  const ConsultationState({
    this.doctor = 'Dr. Cecily Welsh',
    this.specialty = 'Endocrinology',
    this.initials = 'CW',
    this.price = r'$45',
    this.time = '10:30',
    this.type = 'video',
    this.visit,
    this.doctorId,
    this.appointmentId,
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
  String _initials(String doctor) => doctor
      .replaceFirst('Dr. ', '')
      .split(' ')
      .where((x) => x.isNotEmpty)
      .take(2)
      .map((x) => x[0])
      .join()
      .toUpperCase();

  /// true = اتحجز، false = الوقت متحجوز أو البيانات ناقصة
  Future<bool> book(String date, String type, {String reason = ''}) async {
    final visit = MedicalVisit(state.doctor, state.specialty, date,
        upcoming: true, type: type, doctorId: state.doctorId);
    final startAt = ConsultationState(visit: visit).scheduledAt;
    final doctorId = state.doctorId;
    if (startAt == null || doctorId == null) return false;

    final oldId = state.appointmentId; // لو ده Reschedule
    final oldAt = state.scheduledAt;

    final id = await AppointmentsRepo.book(
        doctorUid: doctorId,
        doctorName: state.doctor,
        specialty: state.specialty,
        startAt: startAt,
        type: type,
        reason: reason);
    if (id == null) return false;

// Remove the old local visit when rescheduling
    if (oldId != null && oldAt != null) {
      await AppointmentsRepo.cancel(oldId, doctorId, oldAt);

      if (state.visit != null) {
        MedicalStore.instance.removeVisit(state.visit!);
      }
    }

// Add the successfully booked visit to the patient's visits list
    MedicalStore.instance.addVisit(visit);
    emit(ConsultationState(
        doctor: state.doctor,
        specialty: state.specialty,
        initials: state.initials,
        price: state.price,
        time: state.time,
        type: type,
        visit: visit,
        doctorId: doctorId,
        appointmentId: id));
    return true;
  }

  Future<void> cancel() async {
    final id = state.appointmentId,
        doctorId = state.doctorId,
        at = state.scheduledAt;
    if (id != null && doctorId != null && at != null) {
      await AppointmentsRepo.cancel(id, doctorId, at);
    }
    reset();
  }

  /// تفتح موعد موجود من قايمة Visits (بدل openVisit)
  void openAppointment(String id, Map<String, dynamic> m) {
    final at = (m['startAt'] as Timestamp).toDate();
    final doctor = (m['doctorName'] ?? '') as String;
    final specialty = (m['specialty'] ?? '') as String;
    final type = (m['type'] ?? 'video') as String;
    emit(ConsultationState(
      doctor: doctor,
      specialty: specialty,
      initials: _initials(doctor),
      type: type,
      time: at.toIso8601String().split('T').last.substring(0, 5),
      doctorId: m['doctorId'] as String?,
      appointmentId: id,
      visit: MedicalVisit(doctor, specialty, at.toIso8601String(),
          upcoming: m['status'] == 'upcoming',
          type: type,
          doctorId: m['doctorId'] as String?,
          followUp: m['followUp'] == true),
    ));
  }

  void reset() => emit(const ConsultationState());
}
