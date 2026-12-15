import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/care_palette.dart';
import '../../../../core/app_routes.dart';
import '../../../../data/auth_cubit.dart';
import '../../../../data/auth_service.dart';
import '../../../../data/doctor_workspace.dart';
import '../../theme.dart';

class DoctorHomeScreen extends StatelessWidget {
  const DoctorHomeScreen({super.key});

  String _initials(String? name) {
    final value = (name ?? 'Doctor').trim();
    if (value.isEmpty) return 'DR';

    return value
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .take(2)
        .map((e) => e[0].toUpperCase())
        .join();
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>();

    return Container(
      decoration: AppDecor.background,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              // Doctor header
              Row(
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: CarePalette.avatar,
                    child: Text(
                      _initials(auth.name),
                      style: const TextStyle(
                        color: CarePalette.navy,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dr. ${auth.name ?? 'Doctor'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: CarePalette.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          AuthService.instance.doctorSpecialty ??
                              'Medical Doctor',
                          style: const TextStyle(
                            fontSize: 13,
                            color: CarePalette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: CarePalette.line),
                    ),
                    child: IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: CarePalette.navy,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // Greeting
              const Text(
                'Good day, Doctor!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: CarePalette.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _formatDate(DateTime.now()),
                style: const TextStyle(
                  fontSize: 14,
                  color: CarePalette.muted,
                ),
              ),

              const SizedBox(height: 24),

              // Verification notice
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: CarePalette.teal,
                        size: 23,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Credential review pending',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: CarePalette.ink,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Your verification status is being reviewed.',
                              style: TextStyle(
                                fontSize: 13,
                                color: CarePalette.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Today's schedule heading
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Today's overview",
                    style: AppText.h2,
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.doctorSchedule,
                      );
                    },
                    child: const Text('View schedule'),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              // Schedule data
              FutureBuilder<List<DoctorAppointment>>(
                future: DoctorWorkspace.schedule(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(18),
                        child: Text('Unable to load appointments.'),
                      ),
                    );
                  }

                  if (!snapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(30),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final appointments = snapshot.data!;
                  final nextAppointment =
                      appointments.isNotEmpty ? appointments.first : null;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Statistics
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              title: 'Upcoming',
                              value: appointments.length.toString(),
                              icon: Icons.calendar_month_rounded,
                              color: CarePalette.navy,
                              background: CarePalette.blueTint,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              title: 'Next visit',
                              value: nextAppointment == null
                                  ? '--'
                                  : _formatTime(nextAppointment.at),
                              icon: Icons.access_time_rounded,
                              color: CarePalette.teal,
                              background: CarePalette.mint,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 26),

                      // Next consultation
                      const Text(
                        'Next consultation',
                        style: AppText.h2,
                      ),
                      const SizedBox(height: 12),

                      if (nextAppointment == null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: CarePalette.line),
                          ),
                          child: const Column(
                            children: [
                              Icon(
                                Icons.event_available_outlined,
                                size: 42,
                                color: CarePalette.teal,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'No upcoming appointments',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: CarePalette.ink,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Your upcoming consultations will appear here.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: CarePalette.muted,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        _AppointmentCard(
                          appointment: nextAppointment,
                          dateText: _formatDate(nextAppointment.at),
                          timeText: _formatTime(nextAppointment.at),
                          onTap: () async {
                            final patient = await DoctorWorkspace.loadPatient(
                              nextAppointment.patientId,
                              nextAppointment.patientName,
                            );

                            if (!context.mounted) return;

                            DoctorWorkspace.select(
                              patient,
                              at: nextAppointment.at,
                              appointmentId: nextAppointment.id,
                            );

                            Navigator.pushNamed(
                              context,
                              AppRoutes.patientFile,
                            );
                          },
                        ),

                      const SizedBox(height: 26),

                      // Upcoming appointments
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Upcoming appointments',
                            style: AppText.h2,
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pushNamed(
                                context,
                                AppRoutes.doctorSchedule,
                              );
                            },
                            child: const Text('See all'),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      if (appointments.length <= 1)
                        const Card(
                          child: ListTile(
                            leading: Icon(
                              Icons.event_note_outlined,
                              color: CarePalette.teal,
                            ),
                            title: Text('No other upcoming appointments'),
                          ),
                        )
                      else
                        ...appointments.skip(1).take(3).map(
                          (appointment) {
                            return Card(
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 7,
                                ),
                                leading: CircleAvatar(
                                  backgroundColor: CarePalette.blueTint,
                                  child: Text(
                                    appointment.initials,
                                    style: const TextStyle(
                                      color: CarePalette.navy,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(appointment.patientName),
                                subtitle: Text(
                                  '${_formatDate(appointment.at)} · '
                                  '${_formatTime(appointment.at)}',
                                ),
                                trailing: const Icon(
                                  Icons.chevron_right_rounded,
                                  color: CarePalette.muted,
                                ),
                                onTap: () async {
                                  final patient =
                                      await DoctorWorkspace.loadPatient(
                                    appointment.patientId,
                                    appointment.patientName,
                                  );

                                  if (!context.mounted) return;

                                  DoctorWorkspace.select(
                                    patient,
                                    at: appointment.at,
                                    appointmentId: appointment.id,
                                  );

                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.patientFile,
                                  );
                                },
                              ),
                            );
                          },
                        ),

                      const SizedBox(height: 18),

                      // Patients button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.doctorPatients,
                            );
                          },
                          icon: const Icon(Icons.people_outline_rounded),
                          label: const Text('View all patients'),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        // Existing bottom navigation preserved
        // bottomNavigationBar: SafeArea(
        //   child: Padding(
        //     padding: AppDecor.bottomPadding,
        //     child: ClipRRect(
        //       borderRadius: BorderRadius.circular(18),
        //       child: NavigationBar(
        //         onDestinationSelected: (index) {
        //           if (index == 1) {
        //             Navigator.pushNamed(
        //               context,
        //               AppRoutes.doctorPatients,
        //             );
        //           }

        //           if (index == 2) {
        //             Navigator.pushNamed(
        //               context,
        //               AppRoutes.doctorSchedule,
        //             );
        //           }

        //           if (index == 3) {
        //             Navigator.pushNamed(
        //               context,
        //               AppRoutes.doctorAccount,
        //             );
        //           }
        //         },
        //         selectedIndex: 0,
        //         destinations: const [
        //           NavigationDestination(
        //             icon: Icon(Icons.home_outlined),
        //             selectedIcon: Icon(Icons.home),
        //             label: 'Home',
        //           ),
        //           NavigationDestination(
        //             icon: Icon(Icons.people_outline),
        //             selectedIcon: Icon(Icons.people),
        //             label: 'Patients',
        //           ),
        //           NavigationDestination(
        //             icon: Icon(Icons.calendar_today_outlined),
        //             selectedIcon: Icon(Icons.calendar_today),
        //             label: 'Schedule',
        //           ),
        //           NavigationDestination(
        //             icon: Icon(Icons.person_outline),
        //             selectedIcon: Icon(Icons.person),
        //             label: 'Profile',
        //           ),
        //         ],
        //       ),
        //     ),
        //   ),
        // ),
      ),
    );
  }
}

// Statistics card
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Color background;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CarePalette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 15),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: CarePalette.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: CarePalette.muted,
            ),
          ),
        ],
      ),
    );
  }
}

// Next appointment card
class _AppointmentCard extends StatelessWidget {
  final DoctorAppointment appointment;
  final String dateText;
  final String timeText;
  final VoidCallback onTap;

  const _AppointmentCard({
    required this.appointment,
    required this.dateText,
    required this.timeText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: CarePalette.navy,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.video_call_outlined,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'UP NEXT',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  appointment.followUp ? 'Follow-up' : 'Consultation',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: Colors.white,
                child: Text(
                  appointment.initials,
                  style: const TextStyle(
                    color: CarePalette.navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.patientName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$dateText · $timeText',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: CarePalette.navy,
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text('Open patient file'),
            ),
          ),
        ],
      ),
    );
  }
}
