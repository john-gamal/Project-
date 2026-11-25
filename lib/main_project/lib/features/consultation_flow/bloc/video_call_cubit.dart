import 'package:flutter_bloc/flutter_bloc.dart';

class VideoCallStateData {
  final bool micOn;
  final bool camOn;
  const VideoCallStateData({this.micOn = true, this.camOn = true});
}
class VideoCallCubit extends Cubit<VideoCallStateData> {
  VideoCallCubit() : super(const VideoCallStateData());
  void setMicOn(bool value) => emit(VideoCallStateData(micOn: value, camOn: state.camOn));
  void setCamOn(bool value) => emit(VideoCallStateData(micOn: state.micOn, camOn: value));
}
