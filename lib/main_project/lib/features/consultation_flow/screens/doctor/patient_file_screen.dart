import 'package:flutter/material.dart';
import '../../../../core/app_routes.dart';
import '../../../../data/doctor_workspace.dart';
import '../../theme.dart';

class PatientFileScreen extends StatelessWidget {
  const PatientFileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = DoctorWorkspace.selected;

    if (p == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Patient file')),
        body: const Center(child: Text('Select a patient first')),
      );
    }

    final record = p.record;

    final allergies =
        (record['allergies'] as List? ?? []).whereType<Map>().toList();

    final documents =
        (record['documents'] as List? ?? []).whereType<Map>().toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Patient file')),
      body: ListView(
        padding: AppDecor.pagePadding,
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(p.initials)),
              title: Text(p.name),
              subtitle: Text(
                'Date of birth: ${record['birthDate'] ?? 'Not provided'}',
              ),
            ),
          ),
          const Text('Personal information', style: AppText.section),
          _info('Phone', record['phone']),
          _info('Height',
              record['height'] == null ? null : '${record['height']} cm'),
          _info('Weight',
              record['weight'] == null ? null : '${record['weight']} kg'),
          const Text('Allergies', style: AppText.section),
          if (allergies.isEmpty)
            _empty('No allergies recorded')
          else
            for (final a in allergies)
              Card(
                child: ListTile(
                  title: Text('${a['name'] ?? ''}'),
                  subtitle: Text(
                    '${a['severity'] ?? ''} · ${a['reaction'] ?? ''}',
                  ),
                ),
              ),
          for (final entry in [
            ('Medical conditions', 'conditions'),
            ('Medications', 'medications'),
            ('Past medical history', 'pastHistory'),
          ]) ...[
            Text(entry.$1, style: AppText.section),
            if (p.strings(entry.$2).isEmpty)
              _empty('No information recorded')
            else
              for (final value in p.strings(entry.$2))
                Card(child: ListTile(title: Text(value))),
          ],
          const Text('Medical documents', style: AppText.section),
          if (documents.isEmpty)
            _empty('No documents uploaded')
          else
            for (final doc in documents)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text('${doc['title'] ?? 'Document'}'),
                  subtitle: Text(
                    '${doc['category'] ?? 'Document'} · '
                    '${doc['date'] ?? ''}',
                  ),
                ),
              ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: AppDecor.bottomPadding,
          child: ElevatedButton(
            onPressed: () async {
              final id = DoctorWorkspace.appointmentId ??
                  await DoctorWorkspace.nextAppointmentId(p.id);
              if (id == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content:
                        Text('No upcoming appointment with this patient')));
                return;
              }
              DoctorWorkspace.appointmentId = id;
              DoctorWorkspace.visitDate = DateTime.now();
              await DoctorWorkspace.markInProgress(id);
              if (context.mounted) {
                Navigator.pushNamed(context, AppRoutes.videoCall);
              }
            },
            child: const Text('Start call'),
          ),
        ),
      ),
    );
  }

  Widget _info(String title, dynamic value) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(
          value == null || value.toString().isEmpty
              ? 'Not provided'
              : value.toString(),
        ),
      ),
    );
  }

  Widget _empty(String message) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(message),
    );
  }
}
