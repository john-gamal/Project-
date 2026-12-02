import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/follow_up_cubit.dart';
import '../../../../core/app_routes.dart';
import '../../../../data/doctor_workspace.dart';
import '../../theme.dart';

class FollowUpScreen extends StatelessWidget {
  const FollowUpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = context.watch<FollowUpCubit>();
    final s = c.state;
    final times =
        List.generate(11, (i) => '${12 + i ~/ 2}:${i.isEven ? '00' : '30'}');
    return Scaffold(
        appBar: AppBar(title: const Text('Follow-up')),
        body: ListView(padding: AppDecor.pagePadding, children: [
          Text(
              'When should we see ${DoctorWorkspace.selected?.name ?? 'the patient'} again?',
              style: AppText.h2),
          const SizedBox(height: 12),
          const Text('Within seven days of the visit'),
          Wrap(spacing: 8, children: [
            for (final d in c.days)
              ChoiceChip(
                  label: Text('${d.day}/${d.month}'),
                  selected: s.day == d,
                  onSelected: (_) => c.update(day: d))
          ]),
          const SizedBox(height: 20),
          const Text('Time (12 PM – 5 PM)', style: AppText.section),
          Wrap(spacing: 8, children: [
            for (final t in times)
              ChoiceChip(
                  label: Text(t),
                  selected: s.time == t,
                  onSelected: (_) => c.update(time: t))
          ]),
          const SizedBox(height: 20),
          SegmentedButton<String>(segments: const [
            ButtonSegment(value: 'video', label: Text('Video call')),
            ButtonSegment(value: 'clinic', label: Text('In clinic'))
          ], selected: {
            s.mode
          }, onSelectionChanged: (v) => c.update(mode: v.first)),
          const SizedBox(height: 12),
          const Text('Local appointment only. No reminder is sent.'),
        ]),
        bottomNavigationBar: SafeArea(
            child: Padding(
                padding: AppDecor.bottomPadding,
                child: ElevatedButton(
                    onPressed: s.busy
                        ? null
                        : () async {
                            c.update(busy: true);
                            try {
                              await DoctorWorkspace.followUp(
                                  s.appointment, s.mode);
                              if (context.mounted)
                                Navigator.pushReplacementNamed(
                                    context, AppRoutes.followUpConfirmed,
                                    arguments: s);
                            } catch (e) {
                              if (context.mounted)
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text('Could not schedule: $e')));
                            } finally {
                              if (!c.isClosed) c.update(busy: false);
                            }
                          },
                    child: const Text('Schedule follow-up')))));
  }
}
