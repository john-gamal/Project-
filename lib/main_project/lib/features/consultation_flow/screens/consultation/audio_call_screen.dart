import 'package:flutter/material.dart';
import '../../../../data/doctor_workspace.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../../../core/app_routes.dart';
import '../../bloc/consultation_cubit.dart';
import '../../bloc/call_media_cubit.dart';
import '../../bloc/audio_call_cubit.dart';
import '../../theme.dart';

class AudioCallScreen extends StatefulWidget {
  const AudioCallScreen({super.key, this.isDoctor = false});
  final bool isDoctor;
  @override
  State<AudioCallScreen> createState() => _AudioCallScreenState();
}

class _AudioCallScreenState extends State<AudioCallScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<CallMediaCubit>().prepare(video: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = context.watch<CallMediaCubit>().state;
    final speaker = context.watch<AudioCallCubit>().state.speaker;
    final booking = context.watch<ConsultationCubit>().state;
    final name = widget.isDoctor
        ? (DoctorWorkspace.selected?.name ?? 'Patient')
        : booking.doctor;
    return Container(
      decoration: AppDecor.darkBackground,
      child: Scaffold(
          body: SafeArea(
              child: Column(children: [
        const Spacer(flex: 2),
        CircleAvatar(
            radius: 64,
            backgroundColor: AppColors.avatarBg,
            child: Text(widget.isDoctor ? 'PT' : booking.initials,
                style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy))),
        const SizedBox(height: 20),
        Text(name, style: AppText.h1.copyWith(color: AppColors.white)),
        const SizedBox(height: 8),
        const Text('Audio-only · local microphone test',
            style: AppText.onDarkSoft),
        const SizedBox(height: 8),
        Text(
            media.ready
                ? 'Microphone captured on this device'
                : media.error ?? 'Opening microphone…',
            style: AppText.onDarkSoft,
            textAlign: TextAlign.center),
        if (!media.microphoneOn)
          const Text('Microphone muted', style: AppText.onDarkSoft),
        const Spacer(flex: 3),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton.filled(
            tooltip: media.microphoneOn ? 'Mute' : 'Unmute',
            onPressed: () => context
                .read<CallMediaCubit>()
                .setMicrophone(!media.microphoneOn),
            style: IconButton.styleFrom(
                backgroundColor:
                    media.microphoneOn ? AppColors.onDarkSoft : AppColors.white,
                foregroundColor: media.microphoneOn
                    ? AppColors.white
                    : AppColors.textPrimary,
                fixedSize: const Size(56, 56)),
            icon: Icon(
                media.microphoneOn ? Icons.mic_none : Icons.mic_off_outlined),
          ),
          const SizedBox(width: 16),
          IconButton.filled(
            tooltip: 'Speaker',
            onPressed: () async {
              final value = !speaker;
              context.read<AudioCallCubit>().setSpeaker(value);
              try {
                await Helper.setSpeakerphoneOn(value);
              } catch (_) {}
            },
            style: IconButton.styleFrom(
                backgroundColor:
                    speaker ? AppColors.white : AppColors.onDarkSoft,
                foregroundColor:
                    speaker ? AppColors.textPrimary : AppColors.white,
                fixedSize: const Size(56, 56)),
            icon: Icon(speaker ? Icons.volume_up : Icons.volume_down_outlined),
          ),
          const SizedBox(width: 16),
          IconButton.filled(
            tooltip: 'End audio test',
            onPressed: () async {
              await context.read<CallMediaCubit>().endSession();
              if (context.mounted)
                Navigator.pushReplacementNamed(
                    context,
                    widget.isDoctor
                        ? AppRoutes.visitSummary
                        : AppRoutes.visitEnded);
            },
            style: IconButton.styleFrom(
                backgroundColor: AppColors.red,
                foregroundColor: AppColors.white,
                fixedSize: const Size(64, 64)),
            icon: const Icon(Icons.call_end),
          ),
        ]),
        const SizedBox(height: 32),
      ]))),
    );
  }
}
