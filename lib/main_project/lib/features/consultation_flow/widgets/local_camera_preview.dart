import '../../../core/care_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../bloc/call_media_cubit.dart';

class LocalCameraPreview extends StatelessWidget {
  const LocalCameraPreview({super.key, this.height = 200});
  final double height;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CallMediaCubit, CallMediaState>(
        builder: (context, media) => Container(
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
              color: CarePalette.ink,
              borderRadius: BorderRadius.circular(20)),
          child: media.isVideo && media.cameraOn && media.ready
              ? RTCVideoView(context.read<CallMediaCubit>().renderer,
                  mirror: true,
                  objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover)
              : Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                      media.loading
                          ? Icons.hourglass_empty
                          : Icons.videocam_off,
                      size: 36,
                      color: Colors.white70),
                  const SizedBox(height: 8),
                  Text(
                      media.error ??
                          (media.isVideo
                              ? 'Camera is off'
                              : 'Audio-only visit'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70)),
                ])),
        ),
      );
}
