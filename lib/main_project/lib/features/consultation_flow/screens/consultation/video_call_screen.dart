import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/app_routes.dart';
import '../../bloc/consultation_cubit.dart';
import '../../bloc/call_media_cubit.dart';
import '../../widgets/local_camera_preview.dart';
import '../../theme.dart';

class VideoCallScreen extends StatefulWidget {
  const VideoCallScreen(
      {super.key,
      this.remoteName,
      this.remoteInitials,
      this.localInitials,
      this.isDoctor = false});
  final String? remoteName;
  final String? remoteInitials;
  final String? localInitials;
  final bool isDoctor;
  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CallMediaCubit>().prepare(video: true);
    });
  }

  Future<void> _confirmEnd() async {
    final accepted = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
              title: const Text('End the call?'),
              content: const Text('End the local camera/microphone test?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(d, false),
                    child: const Text('Stay')),
                TextButton(
                    onPressed: () => Navigator.pop(d, true),
                    child: const Text('End test')),
              ],
            ));
    if (accepted != true || !mounted) return;
    await context.read<CallMediaCubit>().endSession();
    if (mounted)
      Navigator.pushReplacementNamed(context,
          widget.isDoctor ? AppRoutes.visitSummary : AppRoutes.visitEnded);
  }

  @override
  Widget build(BuildContext context) {
    final media = context.watch<CallMediaCubit>().state;
    final booking = context.watch<ConsultationCubit>().state;
    final remoteName = widget.remoteName ?? booking.doctor;
    final remoteInitials = widget.remoteInitials ?? booking.initials;
    return Container(
      decoration: AppDecor.darkBackground,
      child: Scaffold(
          body: SafeArea(
              child: Stack(children: [
        Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          CircleAvatar(
              radius: 70,
              backgroundColor: AppColors.avatarBg,
              child: Text(remoteInitials,
                  style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy))),
          const SizedBox(height: 14),
          Text(remoteName, style: AppText.h2.copyWith(color: Colors.white)),
          const SizedBox(height: 8),
          const Text('No remote peer connected (local preview only)',
              textAlign: TextAlign.center, style: AppText.onDarkSoft),
        ])),
        Positioned(
            top: 12,
            left: 16,
            right: 132,
            child: Text('Video visit · device test', style: AppText.onDark)),
        Positioned(
            top: 12,
            right: 16,
            child:
                SizedBox(width: 110, child: LocalCameraPreview(height: 145))),
        if (media.error != null)
          Positioned(
              top: 175,
              left: 16,
              right: 16,
              child: Text(media.error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent))),
        Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton.filled(
                  tooltip: media.microphoneOn ? 'Mute' : 'Unmute',
                  onPressed: () => context
                      .read<CallMediaCubit>()
                      .setMicrophone(!media.microphoneOn),
                  style: IconButton.styleFrom(
                      backgroundColor: media.microphoneOn
                          ? AppColors.onDarkSoft
                          : AppColors.white,
                      foregroundColor: media.microphoneOn
                          ? Colors.white
                          : AppColors.textPrimary,
                      fixedSize: const Size(56, 56)),
                  icon: Icon(media.microphoneOn
                      ? Icons.mic_none
                      : Icons.mic_off_outlined),
                ),
                const SizedBox(width: 14),
                IconButton.filled(
                  tooltip: media.cameraOn ? 'Camera off' : 'Camera on',
                  onPressed: () =>
                      context.read<CallMediaCubit>().setCamera(!media.cameraOn),
                  style: IconButton.styleFrom(
                      backgroundColor: media.cameraOn
                          ? AppColors.onDarkSoft
                          : AppColors.white,
                      foregroundColor:
                          media.cameraOn ? Colors.white : AppColors.textPrimary,
                      fixedSize: const Size(56, 56)),
                  icon: Icon(media.cameraOn
                      ? Icons.videocam_outlined
                      : Icons.videocam_off_outlined),
                ),
                const SizedBox(width: 14),
                IconButton.filled(
                  tooltip: 'End video test',
                  onPressed: _confirmEnd,
                  style: IconButton.styleFrom(
                      backgroundColor: AppColors.red,
                      foregroundColor: Colors.white,
                      fixedSize: const Size(64, 64)),
                  icon: const Icon(Icons.call_end),
                ),
              ]),
            )),
      ]))),
    );
  }
}
