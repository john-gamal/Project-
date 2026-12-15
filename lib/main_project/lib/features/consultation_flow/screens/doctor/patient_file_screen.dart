import 'package:flutter/material.dart';
import '../../../../core/app_routes.dart';
import '../../../../core/care_palette.dart';
import '../../../../data/doctor_workspace.dart';
import '../../theme.dart';

class PatientFileScreen extends StatelessWidget {
  const PatientFileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = DoctorWorkspace.selected;

    if (p == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Patient File')),
        body: Container(
          decoration: AppDecor.background,
          child: const Center(
            child: Text('Select a patient first'),
          ),
        ),
      );
    }

    final record = p.record;

    final allergies =
        (record['allergies'] as List? ?? []).whereType<Map>().toList();

    final documents =
        (record['documents'] as List? ?? []).whereType<Map>().toList();

    return Scaffold(
      backgroundColor: CarePalette.canvas,
      appBar: AppBar(
        title: const Text('Patient File'),
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: AppDecor.background,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            // Patient information header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: CarePalette.navy,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: CarePalette.navy.withOpacity(0.13),
                    blurRadius: 18,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: CarePalette.mint,
                    child: Text(
                      p.initials,
                      style: const TextStyle(
                        color: CarePalette.navy,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PATIENT PROFILE',
                          style: TextStyle(
                            color: Color(0xFFB8DCD9),
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          p.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'ID: ${p.id}',
                          style: const TextStyle(
                            color: Color(0xFFD5E3EA),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            _sectionTitle(
              'Personal Information',
              Icons.person_outline_rounded,
            ),
            _infoCard(
              icon: Icons.cake_outlined,
              title: 'Date of Birth',
              value: record['birthDate'],
            ),
            _infoCard(
              icon: Icons.phone_outlined,
              title: 'Phone Number',
              value: record['phone'],
            ),
            _infoCard(
              icon: Icons.height_rounded,
              title: 'Height',
              value: record['height'] == null ? null : '${record['height']} cm',
            ),
            _infoCard(
              icon: Icons.monitor_weight_outlined,
              title: 'Weight',
              value: record['weight'] == null ? null : '${record['weight']} kg',
            ),

            const SizedBox(height: 14),

            _sectionTitle(
              'Allergies',
              Icons.warning_amber_rounded,
            ),
            if (allergies.isEmpty)
              _emptyCard(
                Icons.check_circle_outline,
                'No allergies recorded',
              )
            else
              for (final allergy in allergies)
                _detailCard(
                  icon: Icons.warning_amber_rounded,
                  title: '${allergy['name'] ?? 'Unknown allergy'}',
                  subtitle: '${allergy['severity'] ?? 'Severity not specified'}'
                      ' · ${allergy['reaction'] ?? 'No reaction specified'}',
                  iconColor: const Color(0xFFEF5560),
                  iconBackground: const Color(0xFFFDE3E5),
                ),

            const SizedBox(height: 14),

            _sectionTitle(
              'Medical Conditions',
              Icons.medical_information_outlined,
            ),
            _stringSection(
              p.strings('conditions'),
              emptyMessage: 'No medical conditions recorded',
              icon: Icons.health_and_safety_outlined,
            ),

            const SizedBox(height: 14),

            _sectionTitle(
              'Medications',
              Icons.medication_outlined,
            ),
            _stringSection(
              p.strings('medications'),
              emptyMessage: 'No medications recorded',
              icon: Icons.medication_outlined,
            ),

            const SizedBox(height: 14),

            _sectionTitle(
              'Past Medical History',
              Icons.history_rounded,
            ),
            _stringSection(
              p.strings('pastHistory'),
              emptyMessage: 'No medical history recorded',
              icon: Icons.history_rounded,
            ),

            const SizedBox(height: 14),

            _sectionTitle(
              'Medical Documents',
              Icons.folder_open_outlined,
            ),
            if (documents.isEmpty)
              _emptyCard(
                Icons.description_outlined,
                'No documents uploaded',
              )
            else
              for (final doc in documents)
                _detailCard(
                  icon: Icons.description_outlined,
                  title: '${doc['title'] ?? 'Document'}',
                  subtitle: '${doc['category'] ?? 'Document'}'
                      ' · ${doc['date'] ?? ''}',
                ),

            const SizedBox(height: 22),
          ],
        ),
      ),

      // Original Start Call functionality preserved
      bottomNavigationBar: SafeArea(
        child: Container(
          color: CarePalette.canvas.withOpacity(0.95),
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
          child: SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.video_call_rounded),
              label: const Text(
                'Start Call',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPressed: () async {
                final id = DoctorWorkspace.appointmentId ??
                    await DoctorWorkspace.nextAppointmentId(p.id);

                if (id == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'No upcoming appointment with this patient',
                      ),
                    ),
                  );
                  return;
                }

                DoctorWorkspace.appointmentId = id;
                DoctorWorkspace.visitDate = DateTime.now();

                await DoctorWorkspace.markInProgress(id);

                if (context.mounted) {
                  Navigator.pushNamed(context, AppRoutes.videoCall);
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  // Section heading
  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        children: [
          Container(
            width: 35,
            height: 35,
            decoration: BoxDecoration(
              color: CarePalette.mint,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: CarePalette.teal,
              size: 19,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: CarePalette.ink,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // Personal information card
  Widget _infoCard({
    required IconData icon,
    required String title,
    dynamic value,
  }) {
    final displayValue = value == null || value.toString().isEmpty
        ? 'Not provided'
        : value.toString();

    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: CarePalette.line),
      ),
      child: Row(
        children: [
          _iconBox(icon),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: CarePalette.muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  displayValue,
                  style: const TextStyle(
                    color: CarePalette.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Medical detail card
  Widget _detailCard({
    required IconData icon,
    required String title,
    required String subtitle,
    Color iconColor = CarePalette.teal,
    Color iconBackground = CarePalette.mint,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: CarePalette.line),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: CarePalette.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: CarePalette.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Empty state
  Widget _emptyCard(IconData icon, String message) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: CarePalette.line),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: CarePalette.teal,
            size: 21,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: CarePalette.muted,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // List of medical strings
  Widget _stringSection(
    List<String> values, {
    required String emptyMessage,
    required IconData icon,
  }) {
    if (values.isEmpty) {
      return _emptyCard(icon, emptyMessage);
    }

    return Column(
      children: [
        for (final value in values)
          _detailCard(
            icon: icon,
            title: value,
            subtitle: '',
          ),
      ],
    );
  }

  Widget _iconBox(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: CarePalette.mint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: CarePalette.teal,
        size: 20,
      ),
    );
  }
}
