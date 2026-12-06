import '../../../../core/care_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../data/auth_cubit.dart';
import '../../../../data/auth_service.dart';
import '../../../../data/doctor_workspace.dart';
import 'package:flutter/material.dart';
import '../../../../core/app_routes.dart';
import '../../theme.dart';

class DoctorHomeScreen extends StatelessWidget {
  const DoctorHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>();
    return Container(
      decoration: AppDecor.background,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: AppDecor.pagePadding,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.avatarBg,
                  child: Text(
                      (auth.name ?? 'Doctor')
                          .split(' ')
                          .where((x) => x.isNotEmpty)
                          .take(2)
                          .map((x) => x[0].toUpperCase())
                          .join(),
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: AppColors.navy)),
                ),
                title: Text(auth.name ?? 'Doctor'),
                subtitle: Text(AuthService.instance.doctorSpecialty ??
                    'Doctor workspace · Demo'),
                trailing: IconButton(
                  onPressed: () {},
                  icon: const Badge(
                      smallSize: 9, child: Icon(Icons.notifications_none)),
                ),
              ),
              const SizedBox(height: 8),
              const Card(
                child: ListTile(
                  leading:
                      Icon(Icons.pending_actions, color: CarePalette.teal),
                  title: Text('Credential review pending'),
                  subtitle: Text(
                      'This is a demo workspace. Uploading a certificate does not verify a doctor or activate real patient bookings.'),
                ),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Schedule', style: AppText.h2),
                TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.doctorSchedule),
                    child: const Text('View All'))
              ]),
              FutureBuilder<List<DoctorAppointment>>(
                  future: DoctorWorkspace.schedule(),
                  builder: (context, s) {
                    if (s.hasError)
                      return const Text('Unable to load schedule');
                    if (!s.hasData)
                      return const Center(child: CircularProgressIndicator());
                    if (s.data!.isEmpty)
                      return const Card(
                          child: ListTile(
                              title: Text('No upcoming appointments')));
                    return Column(children: [
                      for (final a in s.data!.take(3))
                        Card(
                            child: ListTile(
                          title: Text(a.patientName),
                          subtitle: Text(
                              '${a.at.toString().substring(0, 16)} · ${a.followUp ? 'Follow-up' : 'Consultation'}'),
                          onTap: () async {
                            final p = await DoctorWorkspace.loadPatient(
                                a.patientId, a.patientName);
                            if (!context.mounted) return;
                            DoctorWorkspace.select(p,
                                at: a.at, appointmentId: a.id);
                          },
                        ))
                    ]);
                  }),
              OutlinedButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.doctorPatients),
                  child: const Text('View patients')),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: AppDecor.bottomPadding,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: NavigationBar(
                onDestinationSelected: (i) {
                  if (i == 1)
                    Navigator.pushNamed(context, AppRoutes.doctorPatients);
                  if (i == 2)
                    Navigator.pushNamed(context, AppRoutes.doctorSchedule);
                  if (i == 3)
                    Navigator.pushNamed(context, AppRoutes.doctorAccount);
                },
                selectedIndex: 0,
                destinations: [
                  NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'Home'),
                  NavigationDestination(
                      icon: Icon(Icons.people_outline),
                      selectedIcon: Icon(Icons.people),
                      label: 'Patients'),
                  NavigationDestination(
                      icon: Icon(Icons.calendar_today_outlined),
                      selectedIcon: Icon(Icons.calendar_today),
                      label: 'Schedule'),
                  NavigationDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: 'Profile'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
