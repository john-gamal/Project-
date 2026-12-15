import 'package:flutter/material.dart';

import '../../core/app_routes.dart';
import '../../core/care_palette.dart';
import '../../data/doctor_workspace.dart';

class DoctorScheduleScreen extends StatefulWidget {
  const DoctorScheduleScreen({super.key});

  @override
  State<DoctorScheduleScreen> createState() => _DoctorScheduleScreenState();
}

class _DoctorScheduleScreenState extends State<DoctorScheduleScreen> {
  late Future<List<DoctorAppointment>> _scheduleFuture;

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _scheduleFuture = DoctorWorkspace.schedule();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refreshSchedule() {
    setState(() {
      _scheduleFuture = DoctorWorkspace.schedule();
    });
  }

  List<DoctorAppointment> _filterAppointments(
    List<DoctorAppointment> appointments,
  ) {
    if (_searchQuery.trim().isEmpty) return appointments;

    return appointments.where((appointment) {
      return appointment.patientName.toLowerCase().contains(
            _searchQuery.trim().toLowerCase(),
          );
    }).toList();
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
      'Dec',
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
    return Scaffold(
      backgroundColor: CarePalette.canvas,
      body: SafeArea(
        child: FutureBuilder<List<DoctorAppointment>>(
          future: _scheduleFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: CarePalette.teal,
                ),
              );
            }

            if (snapshot.hasError) {
              return _buildErrorState();
            }

            final appointments = snapshot.data ?? [];
            final filteredAppointments = _filterAppointments(appointments);

            return RefreshIndicator(
              color: CarePalette.teal,
              onRefresh: () async {
                _refreshSchedule();
                await _scheduleFuture;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
                children: [
                  _buildHeader(),
                  const SizedBox(height: 28),
                  const Text(
                    'My Schedule',
                    style: TextStyle(
                      color: CarePalette.ink,
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Keep track of your upcoming consultations.',
                    style: TextStyle(
                      color: CarePalette.muted,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildOverview(appointments.length),
                  const SizedBox(height: 24),
                  _buildSearchField(),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Upcoming appointments',
                        style: TextStyle(
                          color: CarePalette.ink,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${filteredAppointments.length} visits',
                        style: const TextStyle(
                          color: CarePalette.teal,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  if (appointments.isEmpty)
                    _buildEmptyState(
                      icon: Icons.event_available_outlined,
                      title: 'No upcoming appointments',
                      message: 'Your scheduled consultations will appear here.',
                    )
                  else if (filteredAppointments.isEmpty)
                    _buildEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No appointments found',
                      message: 'Try searching with another patient name.',
                    )
                  else
                    ...filteredAppointments.map(
                      (appointment) => _buildAppointmentCard(appointment),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: CarePalette.line),
          ),
          child: IconButton(
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                AppRoutes.doctorHome,
                (route) => route.isFirst,
              );
            },
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: CarePalette.navy,
            ),
            tooltip: 'Back to dashboard',
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: CarePalette.blueTint,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.calendar_month_rounded,
            color: CarePalette.navy,
            size: 23,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'CareVault',
                style: TextStyle(
                  color: CarePalette.navy,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'DOCTOR WORKSPACE',
                style: TextStyle(
                  color: CarePalette.muted,
                  fontSize: 10,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _refreshSchedule,
          icon: const Icon(
            Icons.refresh_rounded,
            color: CarePalette.navy,
          ),
          tooltip: 'Refresh schedule',
        ),
      ],
    );
  }

  Widget _buildOverview(int count) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: CarePalette.navy,
        borderRadius: BorderRadius.circular(21),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.event_note_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upcoming visits',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Your appointment overview',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 31,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CarePalette.line),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Search by patient name',
          hintStyle: const TextStyle(
            color: CarePalette.hint,
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: CarePalette.teal,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                  icon: const Icon(Icons.close_rounded),
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildAppointmentCard(
    DoctorAppointment appointment,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: CarePalette.line),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(19),
          onTap: () => _openPatient(appointment),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: appointment.followUp
                            ? CarePalette.mint
                            : CarePalette.blueTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        appointment.followUp ? 'Follow-up' : 'Consultation',
                        style: TextStyle(
                          color: appointment.followUp
                              ? CarePalette.teal
                              : CarePalette.navy,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: CarePalette.muted,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _formatTime(appointment.at),
                      style: const TextStyle(
                        color: CarePalette.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: CarePalette.blueTint,
                      child: Text(
                        appointment.initials.isEmpty
                            ? 'P'
                            : appointment.initials,
                        style: const TextStyle(
                          color: CarePalette.navy,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appointment.patientName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: CarePalette.ink,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _formatDate(appointment.at),
                            style: const TextStyle(
                              color: CarePalette.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: CarePalette.muted,
                      size: 25,
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                const Divider(color: CarePalette.line),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      appointment.mode.toLowerCase() == 'video'
                          ? Icons.videocam_outlined
                          : Icons.local_hospital_outlined,
                      color: CarePalette.teal,
                      size: 19,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        appointment.mode.toUpperCase(),
                        style: const TextStyle(
                          color: CarePalette.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Text(
                      'View patient',
                      style: TextStyle(
                        color: CarePalette.teal,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openPatient(
    DoctorAppointment appointment,
  ) async {
    try {
      final patient = await DoctorWorkspace.loadPatient(
        appointment.patientId,
        appointment.patientName,
      );

      if (!mounted) return;

      DoctorWorkspace.select(
        patient,
        at: appointment.at,
        appointmentId: appointment.id,
      );

      Navigator.pushNamed(
        context,
        AppRoutes.patientFile,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to open patient file.'),
        ),
      );
    }
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: CarePalette.line),
      ),
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: const BoxDecoration(
              color: CarePalette.blueTint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: CarePalette.navy,
              size: 30,
            ),
          ),
          const SizedBox(height: 17),
          Text(
            title,
            style: const TextStyle(
              color: CarePalette.ink,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: CarePalette.muted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 45,
              color: CarePalette.muted,
            ),
            const SizedBox(height: 15),
            const Text(
              'Unable to load schedule',
              style: TextStyle(
                color: CarePalette.ink,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Please check your connection and try again.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: CarePalette.muted,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _refreshSchedule,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
