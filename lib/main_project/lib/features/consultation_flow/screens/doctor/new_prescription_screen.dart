import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/new_prescription_cubit.dart';
import '../../../../core/app_routes.dart';
import '../../theme.dart';
import '../../../../data/doctor_workspace.dart';

class NewPrescriptionScreen extends StatelessWidget {
  const NewPrescriptionScreen({super.key});
  static const medicines = [
    'Paracetamol',
    'Ibuprofen',
    'Metformin',
    'Amoxicillin',
    'Cetirizine',
    'Omeprazole',
    'Vitamin D',
    'Lisinopril'
  ];
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NewPrescriptionCubit>();
    final p = DoctorWorkspace.selected;
    return Scaffold(
        appBar: AppBar(title: const Text('New prescription')),
        body: ListView(padding: AppDecor.pagePadding, children: [
          Text(p?.name ?? 'Patient', style: AppText.h2),
          if (p != null)
            Card(
                child: ListTile(
                    leading: const Icon(Icons.warning_amber),
                    title: const Text(
                        'Recorded allergies — check before prescribing'),
                    subtitle: Text((p.record['allergies'] as List? ?? [])
                        .map((a) => '${a['name']} (${a['severity']})')
                        .join(', ')))),
          const SizedBox(height: 12),
          Autocomplete<String>(
              initialValue: TextEditingValue(text: cubit.state.medicine),
              optionsBuilder: (v) => v.text.trim().isEmpty
                  ? const Iterable<String>.empty()
                  : medicines.where(
                      (m) => m.toLowerCase().contains(v.text.toLowerCase())),
              onSelected: (v) => cubit.update(medicine: v),
              fieldViewBuilder: (context, controller, focus, onSubmit) =>
                  TextField(
                      controller: controller,
                      focusNode: focus,
                      onChanged: (v) => cubit.update(medicine: v),
                      decoration: const InputDecoration(
                          labelText: 'Medicine name',
                          prefixIcon: Icon(Icons.search)))),
          const Text(
              'Search suggestions are names only, not verified alternatives or clinical advice.'),
          const SizedBox(height: 12),
          TextFormField(
              initialValue: cubit.state.dose,
              onChanged: (v) => cubit.update(dose: v),
              decoration: const InputDecoration(labelText: 'Dose')),
          const SizedBox(height: 12),
          TextFormField(
              initialValue: cubit.state.frequency,
              onChanged: (v) => cubit.update(frequency: v),
              decoration: const InputDecoration(labelText: 'Frequency')),
          const SizedBox(height: 12),
          TextFormField(
              initialValue: cubit.state.duration,
              onChanged: (v) => cubit.update(duration: v),
              decoration: const InputDecoration(labelText: 'Duration')),
        ]),
        bottomNavigationBar: SafeArea(
            child: Padding(
                padding: AppDecor.bottomPadding,
                child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(
                        context, AppRoutes.reviewSign,
                        arguments: cubit.state),
                    child: const Text('Review & Sign')))));
  }
}
