import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/medical_store.dart';
class ConsultationState {
  final String doctor, specialty, initials, price, time, type;
  final MedicalVisit? visit;
  const ConsultationState({this.doctor='Dr. Cecily Welsh',this.specialty='Endocrinology',this.initials='CW',this.price=r'$45',this.time='10:30',this.type='video',this.visit});
}
class ConsultationCubit extends Cubit<ConsultationState> {
  ConsultationCubit():super(const ConsultationState());
  void select(String doctor,String specialty,String initials,String price,{String time='10:30'}) => emit(ConsultationState(doctor:doctor,specialty:specialty,initials:initials,price:price,time:time));
  void openVisit(MedicalVisit visit) => emit(ConsultationState(doctor:visit.doctor,specialty:visit.specialty,initials:visit.doctor.replaceFirst('Dr. ','').split(' ').where((x)=>x.isNotEmpty).take(2).map((x)=>x[0]).join(),visit:visit));
  void book(String date,String type) {
    final v=MedicalVisit(state.doctor,state.specialty,date,upcoming:true);
    if(state.visit!=null) MedicalStore.instance.removeVisit(state.visit!);
    MedicalStore.instance.addVisit(v);
    emit(ConsultationState(doctor:state.doctor,specialty:state.specialty,initials:state.initials,price:state.price,time:state.time,type:type,visit:v));
  }
  void cancel(){if(state.visit!=null) MedicalStore.instance.removeVisit(state.visit!); reset();}
  void reset()=>emit(const ConsultationState());
}
