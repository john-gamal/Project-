import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/app_routes.dart';
import '../../bloc/consultation_cubit.dart';
import '../../bloc/call_media_cubit.dart';
import '../../bloc/waiting_room_cubit.dart';
import '../../widgets/local_camera_preview.dart';
import '../../theme.dart';

class WaitingRoomScreen extends StatefulWidget {
  const WaitingRoomScreen({super.key});
  @override
  State<WaitingRoomScreen> createState() => _WaitingRoomScreenState();
}

class _WaitingRoomScreenState extends State<WaitingRoomScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final visit = context.read<ConsultationCubit>().state;
      context.read<WaitingRoomCubit>().start(visit.scheduledAt);
      context.read<CallMediaCubit>().prepare(video: visit.type != 'audio');
    });
  }

  String _countdown(Duration d) {
    final days = d.inDays;
    final hours = d.inHours.remainder(24).toString().padLeft(2, '0');
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return days > 0 ? '${days}d $hours:$mins:$secs' : '$hours:$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<ConsultationCubit>().state;
    final devices = context.watch<CallMediaCubit>().state;
    final wait = context.watch<WaitingRoomCubit>().state;
    return Container(
      decoration: AppDecor.background,
      child: Scaffold(
        appBar: AppBar(title: const Text('Waiting room')),
        body: ListView(padding: AppDecor.pagePadding, children: [
          if (booking.type != 'audio')
            const LocalCameraPreview(height: 210)
          else
            const Card(
                child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.call, size: 36),
                          SizedBox(width: 12),
                          Text('Audio-only visit'),
                        ]))),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton.filled(
              tooltip: devices.microphoneOn
                  ? 'Mute microphone'
                  : 'Unmute microphone',
              onPressed: () => context
                  .read<CallMediaCubit>()
                  .setMicrophone(!devices.microphoneOn),
              icon: Icon(devices.microphoneOn
                  ? Icons.mic_none
                  : Icons.mic_off_outlined),
            ),
            if (booking.type != 'audio') ...[
              const SizedBox(width: 14),
              IconButton.filled(
                tooltip:
                    devices.cameraOn ? 'Turn camera off' : 'Turn camera on',
                onPressed: () =>
                    context.read<CallMediaCubit>().setCamera(!devices.cameraOn),
                icon: Icon(devices.cameraOn
                    ? Icons.videocam_outlined
                    : Icons.videocam_off_outlined),
              ),
            ],
          ]),
          const SizedBox(height: 18),
          Card(
              child: Padding(
                  padding: AppDecor.cardPadding,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            wait.scheduled
                                ? wait.remaining == Duration.zero
                                    ? 'Your visit time has arrived'
                                    : 'Your visit starts in ${_countdown(wait.remaining)}'
                                : 'Appointment time unavailable',
                            style: AppText.h2),
                        const SizedBox(height: 6),
                        Text(
                            '${booking.doctor} · ${booking.type == 'audio' ? 'Audio' : 'Video'} appointment',
                            style: AppText.caption),
                        if (booking.scheduledAt != null)
                          Text('Scheduled: ${booking.visit?.date}',
                              style: AppText.caption),
                      ]))),
          const SizedBox(height: 12),
          Card(
              child: ListTile(
            leading: Icon(
                devices.ready
                    ? Icons.check_circle_outline
                    : Icons.warning_amber,
                color: devices.ready ? AppColors.green : AppColors.red),
            title: Text(devices.ready
                ? 'Local camera / microphone initialized'
                : devices.error ?? 'Waiting for device permissions'),
            subtitle: const Text('Remote doctor connection not yet integrated'),
          )),
          const SizedBox(height: 8),
          Card(
              child: ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Local call preview'),
            subtitle: const Text(
                'Tap Join to test your device. No doctor will be contacted.'),
            onTap: devices.ready
                ? () => Navigator.pushNamed(
                    context,
                    booking.type == 'audio'
                        ? AppRoutes.audioCall
                        : AppRoutes.videoCall)
                : null,
          )),
          TextButton(
            onPressed: () async {
              await context.read<CallMediaCubit>().endSession();
              if (context.mounted)
                Navigator.pushNamedAndRemoveUntil(
                    context, '/patient/visits', (_) => false);
            },
            child: const Text('Leave queue'),
          ),
        ]),
        bottomNavigationBar: SafeArea(
            child: Padding(
          padding: AppDecor.bottomPadding,
          child: ElevatedButton.icon(
            onPressed: devices.ready
                ? () => Navigator.pushNamed(
                    context,
                    booking.type == 'audio'
                        ? AppRoutes.audioCall
                        : AppRoutes.videoCall)
                : null,
            icon: Icon(booking.type == 'audio' ? Icons.call : Icons.videocam),
            label: const Text('Join local test call'),
          ),
        )),
      ),
    );
  }
}
