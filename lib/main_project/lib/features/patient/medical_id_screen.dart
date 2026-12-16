import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/ui.dart';
import '../../data/medical_store.dart';
import '../extras/core/emergency_card_store.dart';

class MedicalIdScreen extends StatelessWidget {
  const MedicalIdScreen({super.key});

  @override
  Widget build(BuildContext context) => AppShell(
        title: 'Medical ID',
        child: BlocBuilder<MedicalStore, MedicalState>(
          builder: (context, medical) => Column(children: [
            Card(
                color: Colors.white,
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        Icon(Icons.medical_services, color: blue),
                        SizedBox(width: 8),
                        Text('CareVault · Medical ID',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                      ]),
                      const SizedBox(height: 24),
                      Row(children: [
                        CircleAvatar(
                            radius: 35,
                            backgroundColor: softBlue,
                            child: Text(MedicalStore.instance.initials,
                                style: const TextStyle(
                                    color: blue,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800))),
                        const SizedBox(width: 14),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text(medical.patientName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 19)),
                              const SizedBox(height: 4),
                              const Text(
                                  'Personal medical information · local copy',
                                  style: TextStyle(color: muted, fontSize: 11)),
                            ])),
                      ]),
                      const Divider(height: 34),
                      _line(
                          'Date of birth',
                          medical.birthDate.isNotEmpty
                              ? medical.birthDate
                              : 'Not provided'),
                      BlocBuilder<EmergencyCardStore, EmergencyCardState>(
                          builder: (_, card) => _line(
                              'Blood type',
                              card.bloodType.isNotEmpty
                                  ? card.bloodType
                                  : 'Not provided')),
                      _line(
                          'Height', '${medical.height.toStringAsFixed(1)} cm'),
                      _line(
                          'Weight', '${medical.weight.toStringAsFixed(1)} kg'),
                      _line(
                          'Allergies',
                          medical.allergies.isEmpty
                              ? 'Not recorded'
                              : medical.allergies
                                  .map((a) => a.name)
                                  .join(', ')),
                      _line(
                          'Chronic conditions',
                          medical.conditions.isEmpty
                              ? 'Not recorded'
                              : medical.conditions.join(', ')),
                      _line(
                          'Medications',
                          medical.medications.isEmpty
                              ? 'Not recorded'
                              : medical.medications.join(', ')),
                      _line(
                          'Emergency phone',
                          medical.phone.isEmpty
                              ? 'Not provided'
                              : medical.phone),
                    ],
                  ),
                )),
            const SizedBox(height: 18),
            ActionPill('Records',
                icon: Icons.folder_open_outlined,
                onTap: () => go(context, '/patient/records')),
            const SizedBox(height: 10),
            const Text(
                'This card contains user-entered data stored on this device. '
                'It is not a verified medical identity document.',
                style: TextStyle(fontSize: 11, color: muted),
                textAlign: TextAlign.center),
          ]),
        ),
      );

  Widget _line(String title, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 126,
              child: Text(title,
                  style: const TextStyle(color: muted, fontSize: 12))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600))),
        ]),
      );
}
