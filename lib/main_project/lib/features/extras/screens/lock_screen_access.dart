import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/call_helper.dart';
import '../core/emergency_card_store.dart';
import '../widgets/widgets.dart';

class LockScreenAccess extends StatelessWidget {
  const LockScreenAccess({super.key});

  @override
  Widget build(BuildContext context) {
    final store = EmergencyCardStore.instance;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0A0B14), Color(0xFF14172B)],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white70),
                      tooltip: 'Back',
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Monday, October 26',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const Text('9:41',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 88,
                          fontWeight: FontWeight.w300)),
                  const Spacer(),
                  if (store.showOnLockScreen)
                    _card(context, store)
                  else
                    const Text(
                      'Emergency card is hidden from the lock screen.\nTurn it on in Edit emergency card.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  const SizedBox(height: 12),
                  const Text('Only essential info is shown on the lock screen',
                      style: TextStyle(color: Colors.white54, fontSize: 11)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, EmergencyCardStore store) {
    final contact = store.contacts.isEmpty ? null : store.contacts.first;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF262A3D),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            children: [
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Emergency Medical Card',
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700)),
                    Text('Blood type ${store.bloodType} · Allergy: Peanuts (severe)',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          if (contact != null) ...[
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Call emergency contact',
              icon: Icons.call,
              color: AppColors.red,
              onPressed: () =>
                  confirmCall(context, contact.name, number: contact.phone),
            ),
          ],
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.face, size: 14, color: Colors.white70),
              SizedBox(width: 6),
              Text('Unlock with Face ID for full details',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 6),
          Text('Last updated ${store.lastUpdated}',
              style: const TextStyle(color: Colors.white54, fontSize: 11)),
        ],
      ),
    );
  }
}
