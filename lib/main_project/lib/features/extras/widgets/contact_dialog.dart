import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/emergency_card_store.dart';

/// Returns an [EmergencyContact] (save), the string 'remove', or null (cancel).
Future<Object?> showContactDialog(BuildContext context,
    {EmergencyContact? existing}) {
  return showDialog<Object>(
    context: context,
    builder: (_) => _ContactDialog(existing: existing),
  );
}

class _ContactDialog extends StatefulWidget {
  final EmergencyContact? existing;
  const _ContactDialog({this.existing});

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _relation =
      TextEditingController(text: widget.existing?.relation ?? '');
  late final _phone = TextEditingController(text: widget.existing?.phone ?? '');

  @override
  void dispose() {
    _name.dispose();
    _relation.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final relation = _relation.text.trim();
    Navigator.pop(
      context,
      EmergencyContact(_name.text.trim(),
          relation.isEmpty ? 'Contact' : relation, _phone.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add contact' : 'Edit contact'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            TextFormField(
              controller: _relation,
              decoration: const InputDecoration(labelText: 'Relation'),
            ),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone'),
              validator: (v) => (v == null || v.trim().length < 6)
                  ? 'Enter a valid number'
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        if (widget.existing != null)
          TextButton(
            onPressed: () => Navigator.pop(context, 'remove'),
            child: const Text('Remove',
                style: TextStyle(color: AppColors.red)),
          ),
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
