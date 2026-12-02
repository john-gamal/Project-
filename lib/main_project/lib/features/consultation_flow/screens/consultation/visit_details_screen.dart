import '../../bloc/consultation_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../../../../core/app_routes.dart';
import '../../theme.dart';

class VisitDetailsScreen extends StatelessWidget {
  const VisitDetailsScreen({super.key, this.canJoin = true});

  final bool canJoin;

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<ConsultationCubit>().state;
    return Container(
      decoration: AppDecor.background,
      child: Scaffold(
        appBar: AppBar(title: const Text('Visit details')),
        body: ListView(
          padding: AppDecor.pagePadding,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Chip(
                avatar:
                    const Icon(Icons.schedule, size: 16, color: AppColors.blue),
                label: Text('Local demo appointment',
                    style: AppText.label.copyWith(color: AppColors.blue)),
                backgroundColor: AppColors.blueBg,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.avatarBg,
                  child: Text(booking.initials,
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: AppColors.navy)),
                ),
                title: Text(booking.doctor),
                subtitle: Text(booking.specialty),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Column(
                children: [
                  ListTile(
                      title: Text('Date'),
                      trailing: Text(booking.visit?.date ?? 'Not scheduled',
                          style: AppText.label)),
                  Divider(),
                  ListTile(
                      title: Text('Type'),
                      trailing:
                          Text('${booking.type} call', style: AppText.label)),
                  Divider(),
                  ListTile(
                      title: Text('Reason'),
                      trailing:
                          Text('Blood sugar follow-up', style: AppText.label)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.lavenderBg,
                  child: Icon(Icons.folder_outlined, color: AppColors.lavender),
                ),
                title: const Text('Shared documents'),
                subtitle: const Text('Open medical documents'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, '/documents'),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: AppDecor.bottomPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton.icon(
                  onPressed: canJoin
                      ? () => Navigator.pushNamed(context, AppRoutes.secureRoom)
                      : null,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.play_arrow),
                  label: Text(canJoin ? 'Join visit' : 'Join · opens at 10:20'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.bookVisit),
                    child: const Text('Reschedule')),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: AppColors.red),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title:
                          const Text('Cancel this visit?', style: AppText.h2),
                      content: const Text('You can book another time later.',
                          style: AppText.body),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Keep visit')),
                        TextButton(
                          style: TextButton.styleFrom(
                              foregroundColor: AppColors.red),
                          onPressed: () {
                            Navigator.pop(ctx);
                            context.read<ConsultationCubit>().cancel();
                            Navigator.pushNamedAndRemoveUntil(
                                context, '/patient/visits', (r) => false);
                          },
                          child: const Text('Cancel visit'),
                        ),
                      ],
                    ),
                  ),
                  child: const Text('Cancel visit'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
