import '../../bloc/consultation_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/book_visit_cubit.dart';
import 'package:flutter/material.dart';

import '../../../../core/app_routes.dart';
import '../../theme.dart';

class BookVisitScreen extends StatefulWidget {
  const BookVisitScreen({super.key});

  @override
  State<BookVisitScreen> createState() => _BookVisitScreenState();
}

class _BookVisitScreenState extends State<BookVisitScreen> {
  final _days = List.generate(
      5,
      (i) => (
            label: [
              'Mon',
              'Tue',
              'Wed',
              'Thu',
              'Fri',
              'Sat',
              'Sun'
            ][DateTime.now().add(Duration(days: i + 1)).weekday - 1],
            n: i + 1
          ));
  static const _times = ['9:00', '10:00', '10:30', '12:00', '1:30', '3:00'];

  String get _type => context.read<BookVisitCubit>().state.type;
  int get _day => context.read<BookVisitCubit>().state.day;
  String get _time => context.read<BookVisitCubit>().state.time;

  @override
  Widget build(BuildContext context) {
    context.watch<BookVisitCubit>();
    final booking = context.watch<ConsultationCubit>().state;
    final date = DateTime.now().add(Duration(days: _day));
    final dateLabel =
        '${date.year}-${date.month.toString().padLeft(2, "0")}-${date.day.toString().padLeft(2, "0")}';
    return Container(
      decoration: AppDecor.background,
      child: Scaffold(
        appBar: AppBar(title: const Text('Book visit')),
        body: ListView(
          padding: AppDecor.pagePadding,
          children: [
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.avatarBg,
                  child: Text(booking.initials,
                      style: TextStyle(
                          fontWeight: FontWeight.w600, color: AppColors.navy)),
                ),
                title: Text(booking.doctor),
                subtitle: Text('${booking.specialty} · ${booking.price}'),
                trailing: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Change')),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Visit type', style: AppText.section),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                    value: 'video',
                    icon: Icon(Icons.videocam_outlined),
                    label: Text('Video call')),
                ButtonSegment(
                    value: 'audio',
                    icon: Icon(Icons.call_outlined),
                    label: Text('Audio call')),
              ],
              selected: {_type},
              onSelectionChanged: (s) =>
                  context.read<BookVisitCubit>().setType(s.first),
            ),
            const SizedBox(height: 20),
            const Text('Next available days', style: AppText.section),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in _days)
                  ChoiceChip(
                    selected: _day == d.n,
                    onSelected: (_) =>
                        context.read<BookVisitCubit>().setDay(d.n),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    backgroundColor: AppColors.white,
                    label: Padding(
                      padding: const EdgeInsets.symmetric(
                          vertical: 6, horizontal: 4),
                      child: Column(
                        children: [
                          Text(d.label,
                              style: AppText.caption.copyWith(
                                  color: _day == d.n
                                      ? AppColors.placeholder
                                      : AppColors.textSecondary)),
                          Text('${DateTime.now().add(Duration(days: d.n)).day}',
                              style: AppText.h2.copyWith(
                                  color: _day == d.n
                                      ? AppColors.white
                                      : AppColors.textPrimary)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Available times', style: AppText.section),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in _times)
                  ChoiceChip(
                    selected: _time == t,
                    onSelected: (_) =>
                        context.read<BookVisitCubit>().setTime(t),
                    backgroundColor: AppColors.white,
                    label: Text(t,
                        style: AppText.label.copyWith(
                            color: _time == t
                                ? AppColors.white
                                : AppColors.textPrimary)),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('Reason for visit', style: AppText.section),
            const SizedBox(height: 8),
            const TextField(
              decoration: InputDecoration(
                hintText: 'Follow-up on blood sugar levels',
                prefixIcon:
                    Icon(Icons.edit_outlined, color: AppColors.placeholder),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: AppDecor.cardPadding,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Date & time', style: AppText.caption),
                        Text('$dateLabel · $_time', style: AppText.label),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Consultation fee', style: AppText.caption),
                        Text(booking.price, style: AppText.h2),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: AppDecor.bottomPadding,
            child: ElevatedButton.icon(
              onPressed: () async {
                final ok = await context
                    .read<ConsultationCubit>()
                    .book("$dateLabel $_time", _type);
                if (!context.mounted) return;
                if (!ok) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text(
                          'This time was just taken. Please choose another.')));
                  return;
                }
                Navigator.pushReplacementNamed(
                    context, AppRoutes.bookingConfirmed);
              },
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Confirm booking'),
            ),
          ),
        ),
      ),
    );
  }
}
