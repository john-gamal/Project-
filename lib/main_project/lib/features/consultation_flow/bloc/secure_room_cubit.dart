import 'package:flutter_bloc/flutter_bloc.dart';

class SecureRoomStateData {
  final bool camera;
  final bool mic;
  const SecureRoomStateData({this.camera = true, this.mic = true});
}

class SecureRoomCubit extends Cubit<SecureRoomStateData> {
  SecureRoomCubit() : super(const SecureRoomStateData());
  void setCamera(bool value) =>
      emit(SecureRoomStateData(camera: value, mic: state.mic));
  void setMic(bool value) =>
      emit(SecureRoomStateData(camera: state.camera, mic: value));
}
