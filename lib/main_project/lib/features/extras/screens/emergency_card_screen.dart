import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/medical_store.dart';
import '../core/app_colors.dart';
import '../core/call_helper.dart';
import '../core/emergency_card_store.dart';
import '../widgets/widgets.dart';

class EmergencyCardScreen extends StatelessWidget {
  const EmergencyCardScreen({super.key});

  Widget _section(String label, List<Widget> tags) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 6),
          if (tags.isEmpty)
            const Text('Not recorded',
                style: TextStyle(fontSize: 12, color: AppColors.muted))
          else
            Wrap(spacing: 8, runSpacing: 8, children: tags),
          const SizedBox(height: 14),
        ],
      );

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<EmergencyCardStore, EmergencyCardState>(
        builder: (context, emergency) =>
            BlocBuilder<MedicalStore, MedicalState>(
          builder: (context, patient) {
            final contacts = emergency.contacts;
            final parts = patient.patientName.trim().split(RegExp(r'\s+'));
            final initials = parts
                .where((part) => part.isNotEmpty)
                .take(2)
                .map((part) => part[0].toUpperCase())
                .join();
            return GradientScaffold(
              title: 'Emergency card',
              trailing: RoundIconButton(
                icon: Icons.edit_outlined,
                tooltip: 'Edit card',
                onTap: () =>
                    Navigator.pushNamed(context, '/extras/emergency-card/edit'),
              ),
              body: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                children: [
                  WhiteCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.blueSoft,
                            child: Text(initials.isEmpty ? '?' : initials,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.blueText)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(patient.patientName,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800)),
                                Text(
                                    patient.birthDate.isEmpty
                                        ? 'Patient medical card'
                                        : 'Born ${patient.birthDate}',
                                    style: const TextStyle(
                                        fontSize: 12, color: AppColors.muted)),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 9),
                            decoration: BoxDecoration(
                                color: AppColors.red,
                                borderRadius: BorderRadius.circular(16)),
                            child: Column(children: [
                              const Text('Blood',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 11)),
                              Text(emergency.bloodType,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800)),
                            ]),
                          ),
                        ]),
                        const SizedBox(height: 18),
                        _section('Allergies', [
                          for (final a in patient.allergies)
                            Tag('${a.name} · ${a.severity}',
                                bg: AppColors.redSoft, fg: AppColors.redDark),
                        ]),
                        _section('Chronic conditions', [
                          for (final condition in patient.conditions)
                            Tag(condition,
                                bg: AppColors.blueSoft, fg: AppColors.blueText),
                        ]),
                        _section('Key medications', [
                          for (final medicine in patient.medications)
                            Tag(medicine,
                                bg: AppColors.purpleSoft, fg: AppColors.purple),
                        ]),
                        TextButton.icon(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/patient/records'),
                          icon: const Icon(Icons.edit_note),
                          label: const Text('Update medical record'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final contact in contacts) ...[
                    ContactTile(
                      name: contact.name,
                      relation: contact.relation,
                      phone: contact.phone,
                      onAction: () => confirmCall(context, contact.name,
                          number: contact.phone),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Center(
                    child: Text('Last updated ${emergency.lastUpdated}',
                        style: const TextStyle(
                            fontSize: 11, color: AppColors.muted)),
                  ),
                ],
              ),
              bottom: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: PrimaryButton(
                  label: contacts.isEmpty
                      ? 'Add emergency contact'
                      : 'Edit emergency card',
                  icon: Icons.edit,
                  onPressed: () => Navigator.pushNamed(
                      context, '/extras/emergency-card/edit'),
                ),
              ),
            );
          },
        ),
      );
}
