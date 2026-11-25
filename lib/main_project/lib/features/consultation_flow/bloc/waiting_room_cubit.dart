import 'package:flutter_bloc/flutter_bloc.dart';

class WaitingRoomStateData {
  final bool micOn;
  final bool camOn;
  const WaitingRoomStateData({this.micOn = true, this.camOn = true});
}
class WaitingRoomCubit extends Cubit<WaitingRoomStateData> {
  WaitingRoomCubit() : super(const WaitingRoomStateData());
  void setMicOn(bool value) => emit(WaitingRoomStateData(micOn: value, camOn: state.camOn));
  void setCamOn(bool value) => emit(WaitingRoomStateData(micOn: state.micOn, camOn: value));
}
