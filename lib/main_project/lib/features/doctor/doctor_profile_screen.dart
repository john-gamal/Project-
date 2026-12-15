import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/care_palette.dart';
import '../../core/app_routes.dart';
import '../../data/auth_cubit.dart';
import '../../data/auth_service.dart';

class DoctorAccountScreen extends StatelessWidget {
  const DoctorAccountScreen({super.key});

  String _getInitials(String? name) {
    if (name == null || name.trim().isEmpty) return 'DR';

    final parts = name.trim().split(RegExp(r'\s+'));

    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>();
    final details = AuthService.instance;

    return Scaffold(
      backgroundColor: CarePalette.canvas,
      appBar: AppBar(
        backgroundColor: CarePalette.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Doctor Profile',
          style: TextStyle(
            color: CarePalette.ink,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Doctor information header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    CarePalette.navy,
                    CarePalette.teal,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: Colors.white.withOpacity(0.18),
                    child: Text(
                      _getInitials(auth.name),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    auth.name ?? 'Doctor',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    auth.email ?? '',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.medical_services_outlined,
                          color: Colors.white,
                          size: 15,
                        ),
                        SizedBox(width: 7),
                        Text(
                          'Doctor Account',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            _sectionTitle('Professional information'),
            const SizedBox(height: 12),

            _infoCard([
              _InfoItem(
                icon: Icons.medical_information_outlined,
                title: 'Specialty',
                value: details.doctorSpecialty ?? 'Not provided',
              ),
              _InfoItem(
                icon: Icons.badge_outlined,
                title: 'License number',
                value: details.doctorLicenseNumber ?? 'Not available',
              ),
              _InfoItem(
                icon: Icons.description_outlined,
                title: 'Certificate file',
                value: details.doctorProofName ?? 'No certificate supplied',
                last: true,
              ),
            ]),

            const SizedBox(height: 22),

            _sectionTitle('Verification status'),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7E8),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFF2D9A8),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.pending_actions,
                    color: Color(0xFFB7791F),
                    size: 25,
                  ),
                  SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pending verification',
                          style: TextStyle(
                            color: Color(0xFF895B13),
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Your submitted credentials are awaiting review. '
                          'The demo access period does not mean your '
                          'professional license has been verified.',
                          style: TextStyle(
                            color: Color(0xFF876B3C),
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            _sectionTitle('Security'),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: CarePalette.line),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: CarePalette.mint,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.fingerprint,
                    color: CarePalette.teal,
                    size: 25,
                  ),
                ),
                title: const Text(
                  'Biometric unlock',
                  style: TextStyle(
                    color: CarePalette.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Enable fingerprint or device biometrics',
                  style: TextStyle(
                    color: CarePalette.muted,
                    fontSize: 12,
                  ),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 15,
                  color: CarePalette.hint,
                ),
                onTap: () async {
                  final enabled =
                      await context.read<AuthCubit>().enableBiometrics();

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        enabled
                            ? 'Biometric unlock enabled'
                            : context.read<AuthCubit>().biometricError,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 22),

            _sectionTitle('Account'),
            const SizedBox(height: 12),

            _actionTile(
              icon: Icons.dashboard_outlined,
              title: 'Doctor dashboard',
              subtitle: 'Return to your dashboard',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.doctorHome);
              },
            ),

            const SizedBox(height: 10),

            _actionTile(
              icon: Icons.logout,
              title: 'Log out',
              subtitle: 'Sign out from your account',
              iconColor: Colors.red,
              onTap: () async {
                await context.read<AuthCubit>().signOut();

                if (!context.mounted) return;

                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/',
                  (_) => false,
                );
              },
            ),
            SizedBox(height: 49),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: CarePalette.ink,
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _infoCard(List<_InfoItem> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CarePalette.line),
      ),
      child: Column(
        children: [
          for (final item in items)
            Column(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 7,
                  ),
                  leading: Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: CarePalette.wash,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      item.icon,
                      color: CarePalette.teal,
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: const TextStyle(
                      color: CarePalette.muted,
                      fontSize: 12,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      item.value,
                      style: const TextStyle(
                        color: CarePalette.ink,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                if (!item.last)
                  const Divider(
                    height: 1,
                    indent: 72,
                    endIndent: 16,
                    color: CarePalette.line,
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = CarePalette.teal,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: CarePalette.line),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 5,
        ),
        leading: Icon(icon, color: iconColor, size: 24),
        title: Text(
          title,
          style: const TextStyle(
            color: CarePalette.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: CarePalette.muted,
            fontSize: 12,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 14,
          color: CarePalette.hint,
        ),
      ),
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String title;
  final String value;
  final bool last;

  const _InfoItem({
    required this.icon,
    required this.title,
    required this.value,
    this.last = false,
  });
}
