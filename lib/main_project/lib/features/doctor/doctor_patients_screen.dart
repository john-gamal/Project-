import 'package:flutter/material.dart';

import '../../core/app_routes.dart';
import '../../core/care_palette.dart';
import '../../data/doctor_workspace.dart';
import '../consultation_flow/theme.dart';

class DoctorPatientsScreen extends StatefulWidget {
  const DoctorPatientsScreen({super.key});

  @override
  State<DoctorPatientsScreen> createState() => _DoctorPatientsScreenState();
}

class _DoctorPatientsScreenState extends State<DoctorPatientsScreen> {
  late Future<List<DoctorPatient>> _patientsFuture;
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _patientsFuture = DoctorWorkspace.patients();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _refreshPatients() {
    setState(() {
      _patientsFuture = DoctorWorkspace.patients();
    });
  }

  List<DoctorPatient> _filterPatients(List<DoctorPatient> patients) {
    if (_searchQuery.trim().isEmpty) return patients;

    return patients.where((patient) {
      return patient.name.toLowerCase().contains(
            _searchQuery.trim().toLowerCase(),
          );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CarePalette.canvas,
      body: SafeArea(
        child: FutureBuilder<List<DoctorPatient>>(
          future: _patientsFuture,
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

            final patients = snapshot.data ?? [];
            final filteredPatients = _filterPatients(patients);

            return RefreshIndicator(
              color: CarePalette.teal,
              onRefresh: () async {
                _refreshPatients();
                await _patientsFuture;
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
                children: [
                  _buildHeader(),
                  const SizedBox(height: 25),
                  const Text(
                    'Your patients',
                    style: AppText.h1,
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Manage patients who have shared their medical records with you.',
                    style: AppText.body,
                  ),
                  const SizedBox(height: 22),
                  _buildSearchField(),
                  const SizedBox(height: 20),
                  _buildPatientsCount(patients.length),
                  const SizedBox(height: 18),
                  if (patients.isEmpty)
                    _buildEmptyState(
                      icon: Icons.people_outline_rounded,
                      title: 'No patients yet',
                      message:
                          'Patients who grant you access to their medical records will appear here.',
                    )
                  else if (filteredPatients.isEmpty)
                    _buildEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No matching patients',
                      message: 'Try searching with a different patient name.',
                    )
                  else ...[
                    const Text(
                      'PATIENT LIST',
                      style: AppText.section,
                    ),
                    const SizedBox(height: 12),
                    for (final patient in filteredPatients)
                      _buildPatientCard(patient),
                  ],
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
        // Back to Doctor Dashboard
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
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: CarePalette.blueTint,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.people_alt_outlined,
            color: CarePalette.navy,
            size: 24,
          ),
        ),

        const SizedBox(width: 13),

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
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        IconButton(
          onPressed: _refreshPatients,
          icon: const Icon(
            Icons.refresh_rounded,
            color: CarePalette.navy,
          ),
          tooltip: 'Refresh patients',
        ),
      ],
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
          hintText: 'Search patients by name',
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

  Widget _buildPatientsCount(int count) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: CarePalette.navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.groups_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Connected patients',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientCard(DoctorPatient patient) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CarePalette.line),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            DoctorWorkspace.select(patient);
            Navigator.pushNamed(
              context,
              AppRoutes.patientFile,
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: CarePalette.blueTint,
                  child: Text(
                    patient.initials.isEmpty ? 'P' : patient.initials,
                    style: const TextStyle(
                      color: CarePalette.navy,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: CarePalette.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Row(
                        children: [
                          Icon(
                            Icons.verified_user_outlined,
                            color: CarePalette.teal,
                            size: 14,
                          ),
                          SizedBox(width: 5),
                          Text(
                            'Shared medical record',
                            style: TextStyle(
                              color: CarePalette.muted,
                              fontSize: 11,
                            ),
                          ),
                        ],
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
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Container(
      margin: const EdgeInsets.only(top: 18),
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
              size: 30,
              color: CarePalette.navy,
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
              'Unable to load patients',
              style: AppText.h2,
            ),
            const SizedBox(height: 8),
            const Text(
              'Please check your connection and try again.',
              textAlign: TextAlign.center,
              style: AppText.body,
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _refreshPatients,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}
