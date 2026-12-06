import '../../../core/care_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/medical_store.dart';
import '../core/app_colors.dart';
import '../core/call_helper.dart';
import '../core/emergency_card_store.dart';
import '../widgets/widgets.dart';

class LockScreenAccess extends StatelessWidget {
  const LockScreenAccess({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<EmergencyCardStore, EmergencyCardState>(
        builder: (context, emergency) =>
            BlocBuilder<MedicalStore, MedicalState>(
          builder: (context, patient) {
            final now = DateTime.now();
            final hour = TimeOfDay.now().format(context);
            return Scaffold(
              body: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [CarePalette.navy, CarePalette.ink],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          onPressed: () => Navigator.maybePop(context),
                          icon: const Icon(Icons.arrow_back,
                              color: Colors.white70),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Emergency lock screen · preview only',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 13)),
                      const SizedBox(height: 14),
                      Text('${now.day}/${now.month}/${now.year}',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 15)),
                      Text(hour,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 64,
                              fontWeight: FontWeight.w300)),
                      const Spacer(),
                      if (emergency.showOnLockScreen)
                        _card(context, emergency, patient)
                      else
                        const Text(
                          'The emergency card preview is hidden.\nEnable it in Edit emergency card.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      const SizedBox(height: 15),
                      const Text(
                          'This preview does not change your device lock screen.',
                          style: TextStyle(color: Colors.white54, fontSize: 11),
                          textAlign: TextAlign.center),
                    ]),
                  ),
                ),
              ),
            );
          },
        ),
      );

  Widget _card(BuildContext context, EmergencyCardState emergency,
      MedicalState patient) {
    final contact =
        emergency.contacts.isEmpty ? null : emergency.contacts.first;
    final severe = patient.allergies
        .where((allergy) => allergy.severity.toLowerCase() == 'severe')
        .map((allergy) => allergy.name)
        .join(', ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CarePalette.ink,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(children: [
        Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
                color: AppColors.red, shape: BoxShape.circle),
            child: const Icon(Icons.warning_amber_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Emergency Medical Card',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w700)),
              Text('Blood type: ${emergency.bloodType}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12)),
              if (severe.isNotEmpty)
                Text('Severe allergies: $severe',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),
        ]),
        if (contact != null) ...[
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Call emergency contact (demo)',
            icon: Icons.call,
            color: AppColors.red,
            onPressed: () =>
                confirmCall(context, contact.name, number: contact.phone),
          ),
        ],
        const SizedBox(height: 10),
        Text('Last updated ${emergency.lastUpdated}',
            style: const TextStyle(color: Colors.white54, fontSize: 11)),
      ]),
    );
  }
}
