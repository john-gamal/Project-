import 'package:flutter/material.dart';
import '../../data/doctor_workspace.dart';
import '../../core/app_routes.dart';

class DoctorScheduleScreen extends StatelessWidget {
  const DoctorScheduleScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Doctor schedule')),
      body: FutureBuilder<List<DoctorAppointment>>(
          future: DoctorWorkspace.schedule(),
          builder: (context, s) {
            if (s.hasError)
              return const Center(child: Text('Unable to load schedule'));
            if (!s.hasData)
              return const Center(child: CircularProgressIndicator());
            if (s.data!.isEmpty)
              return const Center(child: Text('No upcoming appointments'));
            return ListView(padding: const EdgeInsets.all(16), children: [
              for (final a in s.data!)
                Card(
                    child: ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: Text(a.patientName),
                  subtitle: Text(
                      '${a.at.toString().substring(0, 16)} · ${a.followUp ? 'Follow-up' : 'Consultation'} · ${a.mode}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final p = await DoctorWorkspace.loadPatient(
                        a.patientId, a.patientName);
                    if (!context.mounted) return;
                    DoctorWorkspace.select(p, at: a.at, appointmentId: a.id);
                  },
                ))
            ]);
          }));
}
