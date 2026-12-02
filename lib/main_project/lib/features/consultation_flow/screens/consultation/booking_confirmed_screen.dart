import '../../bloc/consultation_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../../../../core/app_routes.dart';
import '../../theme.dart';

class BookingConfirmedScreen extends StatelessWidget {
  const BookingConfirmedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<ConsultationCubit>().state;
    return Container(
      decoration: AppDecor.background,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: AppDecor.pagePadding,
            children: [
              const SizedBox(height: 32),
              const Center(
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.greenBg,
                  child: Icon(Icons.check, size: 44, color: AppColors.green),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Demo booking saved',
                  textAlign: TextAlign.center, style: AppText.h1),
              const SizedBox(height: 6),
              const Text("Saved on this device only. No clinic contacted.",
                  textAlign: TextAlign.center, style: AppText.caption),
              const SizedBox(height: 24),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.avatarBg,
                        child: Text(booking.initials,
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy)),
                      ),
                      title: Text(booking.doctor),
                      subtitle: Text(booking.specialty),
                    ),
                    Divider(),
                    ListTile(
                        leading: Icon(Icons.calendar_today_outlined),
                        title: Text(booking.visit?.date ?? 'Not scheduled')),
                    ListTile(
                        leading: Icon(Icons.videocam_outlined),
                        title: Text('${booking.type} call · demo, not paid')),
                    ListTile(
                        leading: Icon(Icons.edit_note),
                        title: Text('Follow-up on blood sugar levels')),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: AppDecor.bottomPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.visitDetails),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('View visit'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => Navigator.pushNamed(context, '/documents'),
                  child: const Text('Share documents with doctor'),
                ),
                TextButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Calendar integration is not available in this demo')),
                  ),
                  child: const Text('Add to calendar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
