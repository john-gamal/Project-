import '../../../core/care_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/screen_state_cubit.dart';
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/call_helper.dart';
import '../core/emergency_card_store.dart';
import '../widgets/widgets.dart';
import '../../../data/medical_store.dart';

class EditEmergencyCardScreen extends StatefulWidget {
  const EditEmergencyCardScreen({super.key});

  @override
  State<EditEmergencyCardScreen> createState() =>
      _EditEmergencyCardScreenState();
}

class _EditEmergencyCardScreenState extends State<EditEmergencyCardScreen> {
  static const bloodTypes = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  final _store = EmergencyCardStore.instance;
  late final _ui = ScreenStateCubit({
    'bloodType': _store.bloodType,
    'showOnLockScreen': _store.showOnLockScreen,
    'contacts': List<EmergencyContact>.of(_store.contacts)
  });
  String get _bloodType => _ui.read<String>('bloodType');
  bool get _showOnLockScreen => _ui.read<bool>('showOnLockScreen');
  List<EmergencyContact> get _contacts =>
      _ui.read<List<EmergencyContact>>('contacts');
  @override
  void dispose() {
    _ui.close();
    super.dispose();
  }

  Future<void> _openContactDialog({int? index}) async {
    final result = await showContactDialog(context,
        existing: index == null ? null : _contacts[index]);
    if (!mounted) return;
    if (result is EmergencyContact) {
      final updated = List<EmergencyContact>.of(_contacts);
      if (index == null) {
        updated.add(result);
      } else {
        updated[index] = result;
      }
      _ui.set('contacts', updated);
    } else if (result == 'remove' && index != null) {
      final updated = List<EmergencyContact>.of(_contacts)..removeAt(index);
      _ui.set('contacts', updated);
    }
  }

  Future<void> _save() async {
    await _store.save(
      bloodType: _bloodType,
      showOnLockScreen: _showOnLockScreen,
      contacts: _contacts,
    );
    if (!mounted) return;
    showInfo(context, 'Emergency card saved');
    Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ScreenStateCubit, ScreenUiState>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) {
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
                    onTap: () => _ui.set('bloodType', b)))
                .toList(),
          ),
          const SizedBox(height: 16),
          WhiteCard(
            color: CarePalette.wash,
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
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final allergy in MedicalStore.instance.allergies)
                    Tag(allergy.name,
                        bg: AppColors.redSoft, fg: AppColors.redDark),
                  for (final condition in MedicalStore.instance.conditions)
                    Tag(condition,
                        bg: AppColors.blueSoft, fg: AppColors.blueText),
                  for (final medication in MedicalStore.instance.medications)
                    Tag(medication,
                        bg: AppColors.purpleSoft, fg: AppColors.purple),
                ]),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/patient/records'),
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
                      Text('Show in lock screen preview',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w700)),
                      SizedBox(height: 2),
                      Text(
                        'In-app preview only. Does not modify Android/iOS lock screen.',
                        style: TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _showOnLockScreen,
                  onChanged: (v) => _ui.set('showOnLockScreen', v),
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
