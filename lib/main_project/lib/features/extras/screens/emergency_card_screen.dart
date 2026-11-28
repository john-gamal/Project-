import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/call_helper.dart';
import '../core/emergency_card_store.dart';
import '../widgets/widgets.dart';
import 'edit_emergency_card_screen.dart';

class EmergencyCardScreen extends StatelessWidget {
  const EmergencyCardScreen({super.key});

  Widget _section(String label, List<Widget> chips) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: chips),
        const SizedBox(height: 14),
      ],
    );
  }

  void _openEdit(BuildContext context) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const EditEmergencyCardScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final store = EmergencyCardStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final contacts = store.contacts;
        return GradientScaffold(
          title: 'Emergency card',
          trailing: RoundIconButton(
            icon: Icons.edit_outlined,
            tooltip: 'Edit card',
            onTap: () => _openEdit(context),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            children: [
              WhiteCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.blueSoft,
                          child: Text('NA',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.blueText)),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Nadeen Ayman',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800)),
                              Text('22 years · Female',
                                  style: TextStyle(
                                      fontSize: 12, color: AppColors.muted)),
                            ],
                          ),
                        ),
                        Container(
                          width: 64,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                              color: AppColors.red,
                              borderRadius: BorderRadius.circular(16)),
                          child: Column(children: [
                            const Text('Blood',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 11)),
                            Text(store.bloodType,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800)),
                          ]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _section('Allergies', const [
                      Tag('Peanuts · Severe',
                          bg: AppColors.redSoft, fg: AppColors.redDark),
                      Tag('Penicillin · Moderate',
                          bg: AppColors.redSoft, fg: AppColors.redDark),
                    ]),
                    _section('Chronic conditions', const [
                      Tag('Type 2 diabetes',
                          bg: AppColors.blueSoft, fg: AppColors.blueText),
                      Tag('Asthma',
                          bg: AppColors.blueSoft, fg: AppColors.blueText),
                    ]),
                    _section('Key medications', const [
                      Tag('Metformin 500 mg',
                          bg: AppColors.purpleSoft, fg: AppColors.purple),
                      Tag('Albuterol inhaler',
                          bg: AppColors.purpleSoft, fg: AppColors.purple),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final c in contacts) ...[
                ContactTile(
                  name: c.name,
                  relation: c.relation,
                  phone: c.phone,
                  onAction: () => confirmCall(context, c.name, number: c.phone),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 6),
              Center(
                child: Text(
                    'From your medical record · Updated ${store.lastUpdated}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.muted)),
              ),
            ],
          ),
          bottom: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: contacts.isEmpty
                ? PrimaryButton(
                    label: 'Add emergency contact',
                    icon: Icons.add,
                    onPressed: () => _openEdit(context),
                  )
                : PrimaryButton(
                    label: 'Call emergency contact',
                    icon: Icons.call,
                    color: AppColors.red,
                    onPressed: () => confirmCall(context, contacts.first.name,
                        number: contacts.first.phone),
                  ),
          ),
        );
      },
    );
  }
}
