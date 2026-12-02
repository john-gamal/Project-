import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CallMediaState {
  final bool cameraOn;
  final bool microphoneOn;
  final bool isVideo;
  final bool ready;
  final bool loading;
  final String? error;
  const CallMediaState({
    this.cameraOn = true,
    this.microphoneOn = true,
    this.isVideo = true,
    this.ready = false,
    this.loading = false,
    this.error,
  });
  CallMediaState copyWith(
          {bool? cameraOn,
          bool? microphoneOn,
          bool? isVideo,
          bool? ready,
          bool? loading,
          String? error,
          bool clearError = false}) =>
      CallMediaState(
        cameraOn: cameraOn ?? this.cameraOn,
        microphoneOn: microphoneOn ?? this.microphoneOn,
        isVideo: isVideo ?? this.isVideo,
        ready: ready ?? this.ready,
        loading: loading ?? this.loading,
        error: clearError ? null : error ?? this.error,
      );
}

class CallMediaCubit extends Cubit<CallMediaState> {
  CallMediaCubit._() : super(const CallMediaState());
  static final CallMediaCubit instance = CallMediaCubit._();
  String? _account;

  Future<void> loadFor(String email) async {
    await endSession();
    _account = email.trim().toLowerCase();
    final prefs = await SharedPreferences.getInstance();
    emit(state.copyWith(
      cameraOn: prefs.getBool('call_camera_${_account!}') ?? true,
      microphoneOn: prefs.getBool('call_mic_${_account!}') ?? true,
      ready: false,
      loading: false,
    ));
  }

  Future<void> _savePreferences() async {
    if (_account == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('call_camera_${_account!}', state.cameraOn);
    await prefs.setBool('call_mic_${_account!}', state.microphoneOn);
  }

  final RTCVideoRenderer renderer = RTCVideoRenderer();
  MediaStream? _stream;
  bool _rendererReady = false;
  Future<void>? _initializing;

  Future<void> prepare({required bool video}) async {
    if (_initializing != null) await _initializing;
    if (_stream != null && state.isVideo == video) {
      _applyTrackPreferences();
      return;
    }
    final future = _open(video);
    _initializing = future;
    try {
      await future;
    } finally {
      _initializing = null;
    }
  }

  Future<void> _open(bool video) async {
    emit(state.copyWith(
        loading: true, isVideo: video, ready: false, clearError: true));
    try {
      await _releaseTracks();
      if (!_rendererReady) {
        await renderer.initialize();
        _rendererReady = true;
      }
      final stream = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video':
            video ? {'facingMode': 'user', 'width': 640, 'height': 480} : false,
      });
      _stream = stream;
      renderer.srcObject = video ? stream : null;
      _applyTrackPreferences();
      emit(state.copyWith(loading: false, ready: true, clearError: true));
    } catch (error) {
      await _releaseTracks();
      emit(state.copyWith(
          loading: false,
          ready: false,
          error:
              'Could not open device media. Check camera/microphone permissions: $error'));
    }
  }

  void _applyTrackPreferences() {
    for (final track in _stream?.getAudioTracks() ?? <MediaStreamTrack>[]) {
      track.enabled = state.microphoneOn;
    }
    for (final track in _stream?.getVideoTracks() ?? <MediaStreamTrack>[]) {
      track.enabled = state.cameraOn && state.isVideo;
    }
  }

  void setMicrophone(bool value) {
    emit(state.copyWith(microphoneOn: value));
    _applyTrackPreferences();
    _savePreferences();
  }

  void setCamera(bool value) {
    if (!state.isVideo) return;
    emit(state.copyWith(cameraOn: value));
    _applyTrackPreferences();
    _savePreferences();
  }

  Future<String> testDevices() async {
    final video = state.isVideo;
    if (_initializing != null) await _initializing;
    await _releaseTracks();
    emit(state.copyWith(loading: true, ready: false, clearError: true));
    final recorder = AudioRecorder();
    bool receivedSamples = false;
    int peak = 0;
    String result;
    try {
      if (!await recorder.hasPermission()) {
        result = 'Microphone permission denied. Enable it in phone Settings.';
      } else {
        final source = await recorder.startStream(const RecordConfig(
            encoder: AudioEncoder.pcm16bits,
            sampleRate: 16000,
            numChannels: 1));
        final subscription = source.listen((bytes) {
          receivedSamples = receivedSamples || bytes.isNotEmpty;

          for (var i = 0; i + 1 < bytes.length; i += 2) {
            var value = bytes[i] | (bytes[i + 1] << 8);
            if (value >= 32768) value -= 65536;
            if (value.abs() > peak) peak = value.abs();
          }
        });
        await Future<void>.delayed(const Duration(seconds: 2));
        await subscription.cancel();
        await recorder.stop();
        if (!receivedSamples) {
          result =
              'Microphone did not deliver audio samples. Check permissions.';
        } else if (peak < 120) {
          result =
              'Microphone captured quiet audio. Speak near the mic and retry.';
        } else {
          result = 'Microphone test passed: live audio input detected.';
        }
      }
    } catch (e) {
      result = 'Microphone test failed: $e';
    } finally {
      await recorder.dispose();
      await prepare(video: video);
    }
    if (state.error != null) return '$result\nCamera/media: ${state.error}';
    if (video)
      return '$result\nCamera preview is ${state.ready ? 'ready' : 'not ready'}.';
    return '$result\nAudio-only: camera was not requested.';
  }

  Future<void> _releaseTracks() async {
    final stream = _stream;
    _stream = null;
    if (_rendererReady) renderer.srcObject = null;
    if (stream != null) {
      for (final track in stream.getTracks()) {
        track.stop();
      }
      await stream.dispose();
    }
  }

  Future<void> endSession() async {
    if (_initializing != null) await _initializing;
    await _releaseTracks();
    emit(state.copyWith(ready: false, loading: false, clearError: true));
  }

  @override
  Future<void> close() async {
    if (_initializing != null) await _initializing;
    await _releaseTracks();
    if (_rendererReady) await renderer.dispose();
    await super.close();
  }
}
