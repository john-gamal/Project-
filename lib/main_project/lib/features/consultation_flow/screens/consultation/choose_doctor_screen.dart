import '../../bloc/consultation_cubit.dart';
import '../../../../data/auth_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/choose_doctor_cubit.dart';
import 'package:flutter/material.dart';
import '../../../../core/app_routes.dart';
import '../../theme.dart';

class ChooseDoctorScreen extends StatefulWidget {
  const ChooseDoctorScreen({super.key});

  @override
  State<ChooseDoctorScreen> createState() => _ChooseDoctorScreenState();
}

class _ChooseDoctorScreenState extends State<ChooseDoctorScreen> {
  static const _filters = ['All', 'Endocrinology', 'Cardiology', 'GP'];
  static const _doctors = [
    (
      initials: 'CW',
      name: 'Dr. Cecily Welsh',
      info: 'Endocrinologist · 4.9 rating',
      field: 'Endocrinology',
      price: '\$45',
      slots: ['9:00', '10:00', '10:30']
    ),
    (
      initials: 'TW',
      name: 'Dr. Tony Ware',
      info: 'Cardiologist · 4.8 rating',
      field: 'Cardiology',
      price: '\$52',
      slots: ['12:00', '1:30', '3:00']
    ),
    (
      initials: 'RJ',
      name: 'Dr. Richie Jimenez',
      info: 'Immunologist · 4.7 rating',
      field: 'GP',
      price: '\$40',
      slots: ['2:00', '4:30']
    ),
  ];

  late final Future<List<Map<String, dynamic>>> _local =
      AuthService.instance.localAccounts('doctor');
  String get _filter => context.read<ChooseDoctorCubit>().state.filter;

  @override
  Widget build(BuildContext context) {
    context.watch<ChooseDoctorCubit>();
    final visible = _filter == 'All'
        ? _doctors
        : _doctors.where((d) => d.field == _filter).toList();

    return Container(
      decoration: AppDecor.background,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Find a doctor'),
          actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.tune))],
        ),
        body: ListView(
          padding: AppDecor.pagePadding,
          children: [
            const TextField(
              decoration: InputDecoration(
                hintText: 'Search doctor or speciality',
                prefixIcon: Icon(Icons.search, color: AppColors.placeholder),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final f in _filters)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(
                          f,
                          style: AppText.label.copyWith(
                            color: _filter == f
                                ? AppColors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        selected: _filter == f,
                        onSelected: (_) =>
                            context.read<ChooseDoctorCubit>().setFilter(f),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (visible.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(
                    child: Text('No doctors found', style: AppText.caption)),
              ),
            FutureBuilder<List<Map<String, dynamic>>>(
                future: _local,
                builder: (context, snapshot) => Column(children: [
                      for (final d in snapshot.data ?? <Map<String, dynamic>>[])
                        if (_filter == 'All' || d['specialty'] == _filter)
                          Card(
                              child: ListTile(
                                  title: Text(d['name'].toString()),
                                  subtitle: Text(
                                      d['specialty']?.toString() ?? 'Doctor'),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () {
                                    final name = d['name'].toString();
                                    context.read<ConsultationCubit>().select(
                                        name,
                                        d['specialty']?.toString() ?? '',
                                        name.isEmpty
                                            ? '?'
                                            : name[0].toUpperCase(),
                                        '',
                                        doctorId: d['email'] as String);
                                    Navigator.pushNamed(
                                        context, AppRoutes.bookVisit);
                                  })),
                    ])),
            for (final d in visible)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: 12),
                child: Card(
                  child: Column(
                    children: [
                      ListTile(
                        onTap: () {
                          context
                              .read<ConsultationCubit>()
                              .select(d.name, d.field, d.initials, d.price);
                          Navigator.pushNamed(context, AppRoutes.doctorProfile);
                        },
                        leading: CircleAvatar(
                          backgroundColor: AppColors.avatarBg,
                          child: Text(d.initials,
                              style: AppText.label
                                  .copyWith(color: AppColors.navy)),
                        ),
                        title: Text(d.name),
                        subtitle: Text(d.info),
                        trailing: Chip(
                          label: Text(d.price,
                              style: AppText.label
                                  .copyWith(color: AppColors.white)),
                          backgroundColor: AppColors.black,
                        ),
                      ),
                      Padding(
                        padding:
                            const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 14),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final s in d.slots)
                                ActionChip(
                                  label: Text(s),
                                  onPressed: () {
                                    context.read<ConsultationCubit>().select(
                                        d.name, d.field, d.initials, d.price,
                                        time: s);
                                    Navigator.pushNamed(
                                        context, AppRoutes.bookVisit);
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
