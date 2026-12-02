import 'package:flutter/material.dart';
import '../../../../core/app_routes.dart';
import '../../../../data/doctor_workspace.dart';
import '../../theme.dart';

class PatientFileScreen extends StatelessWidget {
  const PatientFileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = DoctorWorkspace.selected;
    return Scaffold(
        appBar: AppBar(title: const Text('Patient file')),
        body: p == null
            ? const Center(child: Text('Select a patient first'))
            : ListView(padding: AppDecor.pagePadding, children: [
                Card(
                    child: ListTile(
                        leading: CircleAvatar(child: Text(p.initials)),
                        title: Text(p.name),
                        subtitle: Text(
                            'Date of birth: ${p.record['birthDate'] ?? ''}'))),
                const Text('Allergies', style: AppText.section),
                for (final a in p.record['allergies'] as List? ?? [])
                  Card(
                      child: ListTile(
                          title: Text('${a['name']}'),
                          subtitle:
                              Text('${a['severity']} · ${a['reaction']}'))),
                for (final key in [
                  'conditions',
                  'medications',
                  'pastHistory'
                ]) ...[
                  Text(key, style: AppText.section),
                  for (final v in p.strings(key))
                    Card(child: ListTile(title: Text(v)))
                ],
              ]),
        bottomNavigationBar: p == null
            ? null
            : SafeArea(
                child: Padding(
                    padding: AppDecor.bottomPadding,
                    child: ElevatedButton(
                        onPressed: () {
                          DoctorWorkspace.visitDate = DateTime.now();
                          Navigator.pushNamed(
                              context, AppRoutes.videoCallDoctor);
                        },
                        child: const Text('Start call')))));
  }
}
