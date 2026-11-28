import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/call_helper.dart';
import '../core/emergency_card_store.dart';
import '../widgets/widgets.dart';

class EditEmergencyCardScreen extends StatefulWidget {
  const EditEmergencyCardScreen({super.key});

  @override
  State<EditEmergencyCardScreen> createState() =>
      _EditEmergencyCardScreenState();
}

class _EditEmergencyCardScreenState extends State<EditEmergencyCardScreen> {
  static const bloodTypes = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  final _store = EmergencyCardStore.instance;
  late String _bloodType = _store.bloodType;
  late bool _showOnLockScreen = _store.showOnLockScreen;
  late final List<EmergencyContact> _contacts = List.of(_store.contacts);

  Future<void> _openContactDialog({int? index}) async {
    final result = await showContactDialog(context,
        existing: index == null ? null : _contacts[index]);
    if (!mounted) return;
    if (result is EmergencyContact) {
      setState(() {
        if (index == null) {
          _contacts.add(result);
        } else {
          _contacts[index] = result;
        }
      });
    } else if (result == 'remove' && index != null) {
      setState(() => _contacts.removeAt(index));
    }
  }

  void _save() {
    _store.save(
      bloodType: _bloodType,
      showOnLockScreen: _showOnLockScreen,
      contacts: _contacts,
    );
    showInfo(context, 'Emergency card saved');
    Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Edit emergency card',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        children: [
          const Text('Blood type',
              style: TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: bloodTypes
                .map((b) => TapChip(b,
                    selected: _bloodType == b,
                    onTap: () => setState(() => _bloodType = b)))
                .toList(),
          ),
          const SizedBox(height: 16),
          WhiteCard(
            color: const Color(0xFFF1ECFC),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [
                  Icon(Icons.sync, size: 16, color: AppColors.muted),
                  SizedBox(width: 6),
                  Text('Synced from your medical record',
                      style: TextStyle(fontSize: 12, color: AppColors.muted)),
                ]),
                const SizedBox(height: 10),
                const Wrap(spacing: 8, runSpacing: 8, children: [
                  Tag('Peanuts', bg: AppColors.redSoft, fg: AppColors.redDark),
                  Tag('Penicillin',
                      bg: AppColors.redSoft, fg: AppColors.redDark),
                  Tag('Type 2 diabetes',
                      bg: AppColors.blueSoft, fg: AppColors.blueText),
                  Tag('Metformin',
                      bg: AppColors.purpleSoft, fg: AppColors.purple),
                ]),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => showInfo(
                      context, 'My record screen is not connected yet (demo)'),
                  style: TextButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      padding: EdgeInsets.zero),
                  child: const Text('Edit in My record ›'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Emergency contacts',
              style: TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 8),
          for (var i = 0; i < _contacts.length; i++) ...[
            ContactTile(
              name: _contacts[i].name,
              relation: _contacts[i].relation,
              phone: _contacts[i].phone,
              editable: true,
              onAction: () => _openContactDialog(index: i),
            ),
            const SizedBox(height: 8),
          ],
          TextButton.icon(
            onPressed: () => _openContactDialog(),
            icon: const Icon(Icons.add),
            label: const Text('Add contact'),
            style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
          ),
          const SizedBox(height: 8),
          WhiteCard(
            child: Row(
              children: [
                const Icon(Icons.lock_outline, color: AppColors.purple),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Show on lock screen',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      SizedBox(height: 2),
                      Text(
                        'Visible without unlocking: blood type, severe allergies, emergency contact',
                        style:
                            TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _showOnLockScreen,
                  onChanged: (v) => setState(() => _showOnLockScreen = v),
                ),
              ],
            ),
          ),
        ],
      ),
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: PrimaryButton(
          label: 'Save card',
          icon: Icons.arrow_forward,
          onPressed: _save,
        ),
      ),
    );
  }
}
