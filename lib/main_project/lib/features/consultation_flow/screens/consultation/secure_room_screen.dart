import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/app_routes.dart';
import '../../bloc/consultation_cubit.dart';
import '../../bloc/call_media_cubit.dart';
import '../../widgets/local_camera_preview.dart';
import '../../theme.dart';

class SecureRoomScreen extends StatefulWidget {
  const SecureRoomScreen({super.key});
  @override
  State<SecureRoomScreen> createState() => _SecureRoomScreenState();
}

class _SecureRoomScreenState extends State<SecureRoomScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final video = context.read<ConsultationCubit>().state.type != 'audio';
      context.read<CallMediaCubit>().prepare(video: video);
    });
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<ConsultationCubit>().state;
    final media = context.watch<CallMediaCubit>().state;
    return Container(
      decoration: AppDecor.background,
      child: Scaffold(
        appBar: AppBar(title: const Text('Secure room')),
        body: ListView(
          padding: AppDecor.pagePadding,
          children: [
            const SizedBox(height: 8),
            const Center(
                child: CircleAvatar(
                    radius: 34,
                    backgroundColor: AppColors.greenBg,
                    child: Icon(Icons.shield_outlined,
                        size: 36, color: AppColors.green))),
            const SizedBox(height: 12),
            const Text('Check your device before joining',
                textAlign: TextAlign.center, style: AppText.h1),
            const SizedBox(height: 8),
            Text(
                booking.type == 'audio'
                    ? 'Audio visit · Camera not needed'
                    : 'Video visit · You control your camera and microphone',
                textAlign: TextAlign.center,
                style: AppText.caption),
            const SizedBox(height: 14),
            Card(
                child: Column(children: [
              const ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('You'),
                  subtitle: Text('Signed-in patient')),
              const Divider(),
              ListTile(
                  leading: const Icon(Icons.medical_services_outlined),
                  title: Text(booking.doctor),
                  subtitle: Text(booking.specialty)),
            ])),
            const SizedBox(height: 12),
            if (media.isVideo) ...[
              const LocalCameraPreview(height: 170),
              const SizedBox(height: 12),
            ],
            Card(
                child: Column(children: [
              if (media.isVideo) ...[
                SwitchListTile(
                  secondary: const Icon(Icons.videocam_outlined),
                  title: const Text('Camera'),
                  subtitle: const Text('Your video is off when disabled'),
                  value: media.cameraOn,
                  onChanged: (v) => context.read<CallMediaCubit>().setCamera(v),
                ),
                const Divider(),
              ],
              SwitchListTile(
                secondary: const Icon(Icons.mic_none),
                title: const Text('Microphone'),
                subtitle: const Text('Muted when disabled'),
                value: media.microphoneOn,
                onChanged: (v) =>
                    context.read<CallMediaCubit>().setMicrophone(v),
              ),
            ])),
            if (media.error != null)
              Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(media.error!,
                      style: const TextStyle(color: Colors.red))),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: media.loading
                  ? null
                  : () async {
                      final result =
                          await context.read<CallMediaCubit>().testDevices();
                      if (!context.mounted) return;
                      showDialog<void>(
                          context: context,
                          builder: (d) => AlertDialog(
                                title: const Text('Device test result'),
                                content: Text(result),
                                actions: [
                                  TextButton(
                                      onPressed: () => Navigator.pop(d),
                                      child: const Text('OK'))
                                ],
                              ));
                    },
              icon: const Icon(Icons.fact_check_outlined),
              label: Text(media.loading
                  ? 'Checking devices…'
                  : media.isVideo
                      ? 'Test mic and camera'
                      : 'Test microphone'),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
            child: Padding(
          padding: AppDecor.bottomPadding,
          child: ElevatedButton.icon(
            onPressed: media.ready && !media.loading
                ? () => Navigator.pushNamed(context, AppRoutes.waitingRoom)
                : null,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Enter waiting room'),
          ),
        )),
      ),
    );
  }
}
