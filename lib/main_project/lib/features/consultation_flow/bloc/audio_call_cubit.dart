import 'package:flutter_bloc/flutter_bloc.dart';

class AudioCallStateData {
  final bool muted;
  final bool speaker;
  const AudioCallStateData({this.muted = true, this.speaker = false});
}

class AudioCallCubit extends Cubit<AudioCallStateData> {
  AudioCallCubit() : super(const AudioCallStateData());
  void setMuted(bool value) =>
      emit(AudioCallStateData(muted: value, speaker: state.speaker));
  void setSpeaker(bool value) =>
      emit(AudioCallStateData(muted: state.muted, speaker: value));
}
