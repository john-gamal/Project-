import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/review_sign_cubit.dart';
import 'package:flutter/material.dart';
import '../../../../core/app_routes.dart';
import '../../theme.dart';
import '../../bloc/new_prescription_cubit.dart';
import '../../../../data/doctor_workspace.dart';

class ReviewSignScreen extends StatefulWidget {
  const ReviewSignScreen({super.key});

  @override
  State<ReviewSignScreen> createState() => _ReviewSignScreenState();
}

class _ReviewSignScreenState extends State<ReviewSignScreen> {
  bool get _confirmed => context.read<ReviewSignCubit>().state.confirmed;
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    context.watch<ReviewSignCubit>();
    final rx = ModalRoute.of(context)?.settings.arguments;
    final prescription =
        rx is NewPrescriptionStateData ? rx : const NewPrescriptionStateData();
    final complete = [
      prescription.medicine,
      prescription.dose,
      prescription.frequency,
      prescription.duration
    ].every((v) => v.trim().isNotEmpty);
    return Scaffold(
        appBar: AppBar(title: const Text('Review prescription')),
        body: ListView(padding: AppDecor.pagePadding, children: [
          Card(
              child: ListTile(
                  title: const Text('Patient'),
                  subtitle: Text(DoctorWorkspace.selected?.name ?? 'Patient'))),
          Card(
              child: ListTile(
                  title: Text(prescription.medicine.isEmpty
                      ? 'No medicine entered'
                      : prescription.medicine),
                  subtitle: Text(
                      '${prescription.dose} · ${prescription.frequency} · ${prescription.duration}'))),
          if (!complete)
            const Text(
                'Complete all prescription fields before signing, or go back to edit.'),
          CheckboxListTile(
              value: _confirmed,
              onChanged: (v) =>
                  context.read<ReviewSignCubit>().setConfirmed(v ?? false),
              title: const Text('I confirm the details are correct')),
        ]),
        bottomNavigationBar: SafeArea(
            child: Padding(
          padding: AppDecor.bottomPadding,
          child: ElevatedButton(
            onPressed: complete && _confirmed && !_saving
                ? () async {
                    setState(() => _saving = true);
                    try {
                      await DoctorWorkspace.saveReport({
                        'medicine': prescription.medicine.trim(),
                        'dose': prescription.dose.trim(),
                        'frequency': prescription.frequency.trim(),
                        'duration': prescription.duration.trim(),
                      });
                      if (!mounted) return;
                      Navigator.pushNamed(context, AppRoutes.savedRecord);
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Could not save: $e')));
                    } finally {
                      if (mounted) setState(() => _saving = false);
                    }
                  }
                : null,
            child: Text(_saving ? 'Saving…' : 'Sign & save'),
          ),
        )));
  }
}
