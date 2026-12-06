import '../../core/care_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/auth_cubit.dart';
import '../../data/auth_service.dart';
import '../../core/app_routes.dart';

class DoctorAccountScreen extends StatelessWidget {
  const DoctorAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>();
    final details = AuthService.instance;
    return Scaffold(
      backgroundColor: CarePalette.canvas,
      appBar: AppBar(title: const Text('Doctor profile')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: Column(children: [
              ListTile(
                leading: const CircleAvatar(
                    child: Icon(Icons.medical_services_outlined)),
                title: Text(auth.name ?? 'Doctor'),
                subtitle: Text(auth.email ?? ''),
              ),
              const Divider(height: 1),
              ListTile(
                  title: const Text('Specialty'),
                  subtitle: Text(details.doctorSpecialty ?? 'Not provided')),
              ListTile(
                  title: const Text('License number'),
                  subtitle:
                      Text(details.doctorLicenseNumber ?? 'Not available')),
              ListTile(
                  title: const Text('Certificate file'),
                  subtitle: Text(details.doctorProofName ??
                      'Older account — no file supplied')),
            ]),
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.pending_actions, color: Colors.deepOrange),
              title: Text('License verification: Pending'),
              subtitle: Text(
                  'The 60-second wait enables demo access only. Credential verification has not been performed.'),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () async {
              final enabled =
                  await context.read<AuthCubit>().enableBiometrics();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(enabled
                          ? 'Biometric unlock enabled'
                          : context.read<AuthCubit>().biometricError)),
                );
              }
            },
            icon: const Icon(Icons.fingerprint),
            label: const Text('Enable biometric unlock'),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRoutes.doctorHome),
            icon: const Icon(Icons.home_outlined),
            label: const Text('Doctor dashboard'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              await context.read<AuthCubit>().signOut();
              if (context.mounted)
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/', (_) => false);
            },
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}
