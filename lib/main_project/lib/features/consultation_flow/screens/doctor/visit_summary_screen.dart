import 'package:flutter/material.dart';
import '../../../../core/app_routes.dart';
import '../../theme.dart';
import '../../../../data/doctor_workspace.dart';

class VisitSummaryScreen extends StatefulWidget {
  const VisitSummaryScreen({super.key});
  @override
  State<VisitSummaryScreen> createState() => _VisitSummaryScreenState();
}

class _VisitSummaryScreenState extends State<VisitSummaryScreen> {
  final _chief = TextEditingController();
  final _diagnosis = TextEditingController();
  final _notes = TextEditingController();

  @override
  void initState() {
    super.initState();
    final d = DoctorWorkspace.draft;
    _chief.text = d['chief'] ?? '';
    _diagnosis.text = d['diagnosis'] ?? '';
    _notes.text = d['notes'] ?? '';
  }

  @override
  void dispose() {
    _chief.dispose();
    _diagnosis.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _continue() {
    DoctorWorkspace.draft = {
      'chief': _chief.text.trim(),
      'diagnosis': _diagnosis.text.trim(),
      'notes': _notes.text.trim(),
    };
    Navigator.pushNamed(context, AppRoutes.newPrescription);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecor.background,
      child: Scaffold(
        appBar: AppBar(title: const Text('Visit summary')),
        body: ListView(
          padding: AppDecor.pagePadding,
          children: [
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.lavenderBg,
                  child: Text(DoctorWorkspace.selected?.initials ?? '?',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.lavender)),
                ),
                title: Text(DoctorWorkspace.selected?.name ?? 'Patient'),
                subtitle: const Text('Video visit'),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _chief,
              decoration: const InputDecoration(labelText: 'Chief complaint'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _diagnosis,
              decoration: const InputDecoration(labelText: 'Diagnosis'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Clinical notes',
                alignLabelWithHint: true,
                hintText: 'Add observations and plan',
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: AppDecor.bottomPadding,
            child: ElevatedButton.icon(
              onPressed: _continue,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Continue to prescription'),
            ),
          ),
        ),
      ),
    );
  }
}
