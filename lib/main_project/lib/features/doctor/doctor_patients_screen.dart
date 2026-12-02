import 'package:flutter/material.dart';
import '../../data/doctor_workspace.dart';
import '../../core/app_routes.dart';

class DoctorPatientsScreen extends StatelessWidget {
  const DoctorPatientsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Patients')),
      body: FutureBuilder<List<DoctorPatient>>(
          future: DoctorWorkspace.patients(),
          builder: (context, s) {
            if (s.hasError)
              return const Center(child: Text('Unable to load patients'));
            if (!s.hasData)
              return const Center(child: CircularProgressIndicator());
            final patients = s.data!;
            if (patients.isEmpty)
              return const Center(child: Text('No linked patients yet.'));
            return ListView(padding: const EdgeInsets.all(16), children: [
              for (final p in patients)
                Card(
                    child: ListTile(
                        leading: CircleAvatar(child: Text(p.initials)),
                        title: Text(p.name),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          DoctorWorkspace.select(p);
                          Navigator.pushNamed(context, AppRoutes.patientFile);
                        }))
            ]);
          }));
}
