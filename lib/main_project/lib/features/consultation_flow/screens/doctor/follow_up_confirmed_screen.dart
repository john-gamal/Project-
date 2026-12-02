import 'package:flutter/material.dart';
import '../../../../core/app_routes.dart';
import '../../../../data/doctor_workspace.dart';
import '../../bloc/follow_up_cubit.dart';
import '../../theme.dart';

class FollowUpConfirmedScreen extends StatelessWidget {
  const FollowUpConfirmedScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    final s = arg is FollowUpStateData ? arg : null;
    return Scaffold(
        appBar: AppBar(title: const Text('Follow-up scheduled')),
        body: ListView(padding: AppDecor.pagePadding, children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 80),
          const Text('Local follow-up saved',
              textAlign: TextAlign.center, style: AppText.h2),
          Card(
              child: Column(children: [
            ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(DoctorWorkspace.selected?.name ?? 'Patient')),
            ListTile(
                leading: const Icon(Icons.calendar_today),
                title: Text(s?.appointment.toString().substring(0, 16) ??
                    'No appointment')),
            ListTile(
                leading: const Icon(Icons.event),
                title: Text(s == null
                    ? 'Unknown'
                    : s.mode == 'video'
                        ? 'Video call'
                        : 'In clinic'))
          ])),
          const Text('No external notification sent.'),
        ]),
        bottomNavigationBar: SafeArea(
            child: Padding(
                padding: AppDecor.bottomPadding,
                child: ElevatedButton(
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context, AppRoutes.doctorHome, (_) => false),
                    child: const Text('Back to home')))));
  }
}
