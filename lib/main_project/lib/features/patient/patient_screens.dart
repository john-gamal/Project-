import '../../core/care_palette.dart';
import '../../core/screen_state_cubit.dart';
import '../consultation_flow/bloc/consultation_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/ui.dart';
import '../../core/cv_widgets.dart';
import '../../data/medical_store.dart';
import '../../data/auth_cubit.dart';

class PatientHomeScreen extends StatelessWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: CarePalette.cvBgTop,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                CarePalette.cvBgTop,
                CarePalette.cvBgMid,
                CarePalette.cvBgBottom
              ],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BlocBuilder<MedicalStore, MedicalState>(
                    builder: (context, _) => Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                              color: Color(0xFFC9D7F8), shape: BoxShape.circle),
                          child: Text(
                            MedicalStore.instance.initials,
                            style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: CarePalette.cvInk),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                MedicalStore.instance.patientName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: CarePalette.cvInk),
                              ),
                              const Text(
                                'Your health, all in one place.',
                                style: TextStyle(
                                    fontSize: 13, color: CarePalette.cvMuted),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => go(context, '/patient/notifications'),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                                color: Colors.white, shape: BoxShape.circle),
                            child: const Icon(Icons.notifications_none,
                                size: 20, color: CarePalette.cvInk),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Health Overview',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w500,
                              color: CarePalette.cvInk),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => go(context, '/patient/records'),
                        child: const Text('View all',
                            style: TextStyle(
                                fontSize: 13, color: CarePalette.cvMuted)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                          child: _metric('Heart rate', '72', 'bpm',
                              Icons.favorite_border, const Color(0xFFEF5560))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _metric(
                              'Blood pressure',
                              '120/80',
                              'mmHg',
                              Icons.monitor_heart_outlined,
                              const Color(0xFF1F2C5C))),
                    ],
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: () => go(context, '/extras/emergency-card'),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDE3E5),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                                color: Color(0xFFEF5560),
                                shape: BoxShape.circle),
                            child: const Icon(Icons.warning_amber_rounded,
                                size: 22, color: Colors.white),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Emergency Medical Card',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: CarePalette.cvInk)),
                                SizedBox(height: 2),
                                Text('Blood type, allergies, contacts',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: CarePalette.cvMuted)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded,
                              size: 22, color: CarePalette.cvInk),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                          child: _shortcut(context, 'Upload',
                              Icons.upload_outlined, '/documents')),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _shortcut(
                              context,
                              'Book visit',
                              Icons.calendar_today_outlined,
                              '/patient/visits')),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _shortcut(context, 'Ask AI',
                              Icons.chat_bubble_outline, '/extras/assistant')),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Your health records',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: CarePalette.cvInk),
                  ),
                  const SizedBox(height: 12),
                  _recordTile(
                      context,
                      'Medical history',
                      'Conditions & past treatments',
                      Icons.medical_information_outlined,
                      '/patient/history'),
                  _recordTile(
                      context,
                      'Allergies',
                      'View your recorded allergies',
                      Icons.health_and_safety_outlined,
                      '/patient/allergies'),
                  _recordTile(
                      context,
                      'Medications',
                      'Current and past prescriptions',
                      Icons.medication_outlined,
                      '/patient/medications'),
                  _recordTile(
                      context,
                      'Labs & measurements',
                      'Lab reports and vitals',
                      Icons.science_outlined,
                      '/patient/labs'),
                ],
              ),
            ),
          ),
        ),
      );

  Widget _card({required Widget child, VoidCallback? onTap, EdgeInsets? pad}) =>
      Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        shadowColor: const Color(0x1417877F),
        elevation: 3,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child:
              Padding(padding: pad ?? const EdgeInsets.all(16), child: child),
        ),
      );

  Widget _shortcut(BuildContext c, String name, IconData icon, String route) =>
      _card(
        onTap: () => go(c, route),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: CarePalette.cvInk),
            const SizedBox(height: 8),
            Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: CarePalette.cvInk)),
          ],
        ),
      );

  Widget _metric(
          String title, String value, String unit, IconData icon, Color bg) =>
      _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                  child: Icon(icon, size: 17, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: CarePalette.cvInk)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text.rich(
              TextSpan(
                text: value,
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w500,
                    color: CarePalette.cvInk),
                children: [
                  TextSpan(
                    text: '  $unit',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        color: CarePalette.cvMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _recordTile(BuildContext c, String title, String subtitle,
          IconData icon, String route) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _card(
          onTap: () => go(c, route),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                    color: CarePalette.cvBgBottom, shape: BoxShape.circle),
                child: Icon(icon, size: 22, color: CarePalette.cvTealDeep),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: CarePalette.cvInk)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: const TextStyle(
                            fontSize: 13, color: CarePalette.cvMuted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  size: 22, color: CarePalette.cvInk),
            ],
          ),
        ),
      );
}

class RecordHubScreen extends StatelessWidget {
  const RecordHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'My Records',
      bottom: const PatientTabs(selected: 1),
      child: BlocBuilder<MedicalStore, MedicalState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      CarePalette.navy,
                      CarePalette.teal,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.folder_special_outlined,
                      color: Colors.white,
                      size: 32,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Your health, all in one place',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Keep track of your medical information and records.',
                      style: TextStyle(
                        color: Colors.white.withOpacity(.85),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SectionTitle('Health overview'),

              Row(
                children: [
                  Expanded(
                    child: _recordStat(
                      'Conditions',
                      state.conditions.length,
                      Icons.favorite_border,
                      const Color(0xFFFFE5E5),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _recordStat(
                      'Allergies',
                      state.allergies.length,
                      Icons.health_and_safety_outlined,
                      const Color(0xFFFFF1DF),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _recordStat(
                      'Medications',
                      state.medications.length,
                      Icons.medication_outlined,
                      CarePalette.mint,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _recordStat(
                      'Documents',
                      state.documents.length,
                      Icons.description_outlined,
                      CarePalette.blueTint,
                    ),
                  ),
                ],
              ),

              const SectionTitle('Medical records'),

              _recordItem(
                context,
                title: 'Medical history',
                subtitle: 'Chronic conditions and past treatments',
                count: state.conditions.length + state.pastHistory.length,
                icon: Icons.medical_information_outlined,
                color: const Color(0xFFFFE5E5),
                route: '/patient/history',
              ),

              _recordItem(
                context,
                title: 'Allergies',
                subtitle: 'Known allergies and reactions',
                count: state.allergies.length,
                icon: Icons.health_and_safety_outlined,
                color: const Color(0xFFFFF1DF),
                route: '/patient/allergies',
              ),

              _recordItem(
                context,
                title: 'Medications',
                subtitle: 'Current and past medications',
                count: state.medications.length,
                icon: Icons.medication_outlined,
                color: CarePalette.mint,
                route: '/patient/medications',
              ),

              _recordItem(
                context,
                title: 'Labs & measurements',
                subtitle: 'Lab reports and vital measurements',
                icon: Icons.science_outlined,
                color: CarePalette.blueTint,
                route: '/patient/labs',
              ),

              _recordItem(
                context,
                title: 'Visits',
                subtitle: 'Upcoming and past appointments',
                count: state.visits.length,
                icon: Icons.calendar_month_outlined,
                color: const Color(0xFFEDE9FF),
                route: '/patient/visits',
              ),

              _recordItem(
                context,
                title: 'My documents',
                subtitle: 'Medical files, scans and reports',
                count: state.documents.length,
                icon: Icons.folder_open_outlined,
                color: const Color(0xFFE5F1FA),
                route: '/documents',
              ),

              const SectionTitle('Important'),

              // Emergency Medical Card
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  go(context, '/extras/emergency-card');
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F0),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFF5D6D6),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFDDDD),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.emergency_outlined,
                          color: Color(0xFFD94B55),
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Emergency Medical Card',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                                color: CarePalette.ink,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Your important medical information',
                              style: TextStyle(
                                color: CarePalette.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right,
                        color: CarePalette.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _recordStat(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CarePalette.line),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: CarePalette.navy,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count.toString(),
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: CarePalette.ink,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: CarePalette.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _recordItem(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required String route,
    int? count,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: CarePalette.line),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 5,
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icon,
            color: CarePalette.navy,
            size: 22,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: CarePalette.ink,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 11,
            color: CarePalette.muted,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (count != null)
              Text(
                count.toString(),
                style: const TextStyle(
                  color: CarePalette.teal,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(width: 5),
            const Icon(
              Icons.chevron_right,
              color: CarePalette.muted,
              size: 20,
            ),
          ],
        ),
        onTap: () => go(context, route),
      ),
    );
  }
}

class MedicalHistoryScreen extends StatefulWidget {
  const MedicalHistoryScreen({super.key});

  @override
  State<MedicalHistoryScreen> createState() => _MedicalHistoryScreenState();
}

class _MedicalHistoryScreenState extends State<MedicalHistoryScreen> {
  final _ui = ScreenStateCubit({'conditions': true});

  bool get current => _ui.read<bool>('conditions');

  @override
  void dispose() {
    _ui.close();
    super.dispose();
  }

  Future<void> _addCondition() async {
    var value = '';

    final result = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Add condition'),
        content: TextField(
          autofocus: true,
          onChanged: (v) => value = v,
          decoration: const InputDecoration(
            labelText: 'Condition name',
            hintText: 'e.g. Diabetes',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (value.trim().isNotEmpty) {
                Navigator.pop(d, value.trim());
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (mounted && result != null) {
      MedicalStore.instance.addCondition(result);
    }
  }

  Future<void> _editPast(int? index) async {
    final controller = TextEditingController(
      text: index == null ? '' : MedicalStore.instance.pastHistory[index],
    );

    final result = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(
          index == null ? 'Add past history' : 'Edit past history',
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Event / treatment / date',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(d, controller.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (!mounted || result == null) return;

    if (index == null) {
      MedicalStore.instance.addPastHistory(result);
    } else {
      MedicalStore.instance.editPastHistory(index, result);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ScreenStateCubit, ScreenUiState>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) => CvScaffold(
        title: 'Medical History',
        action: CvCircleButton(
          icon: Icons.add,
          tooltip: 'Add record',
          onTap: current ? _addCondition : () => _editPast(null),
        ),
        child: BlocBuilder<MedicalStore, MedicalState>(
          builder: (context, _) {
            final conditions = MedicalStore.instance.conditions;
            final history = MedicalStore.instance.pastHistory;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CvSegmented(
                  labels: const ['Conditions', 'Past History'],
                  selected: current ? 0 : 1,
                  onChanged: (i) => _ui.set('conditions', i == 0),
                ),
                CvSectionLabel(
                  current ? 'Chronic conditions' : 'Past medical history',
                ),
                if (current)
                  if (conditions.isEmpty)
                    const CvListTile(
                      title: 'No conditions recorded',
                      subtitle: 'Your chronic conditions will appear here',
                      icon: Icons.favorite_border,
                    )
                  else
                    for (var i = 0; i < conditions.length; i++)
                      CvListTile(
                        title: conditions[i],
                        subtitle: 'Recorded condition',
                        icon: Icons.favorite_border,
                        iconBg: CarePalette.cvBgBottom,
                        iconColor: CarePalette.cvTealDeep,
                        trailing: IconButton(
                          tooltip: 'Delete condition',
                          onPressed: () => MedicalStore.instance
                              .removeCondition(conditions[i]),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: CarePalette.cvMuted,
                          ),
                        ),
                      ),
                if (!current)
                  if (history.isEmpty)
                    const CvListTile(
                      title: 'No past history recorded',
                      subtitle: 'Your previous treatments will appear here',
                      icon: Icons.history,
                    )
                  else
                    for (var i = 0; i < history.length; i++)
                      CvListTile(
                        title: history[i],
                        subtitle: 'Tap to edit this record',
                        icon: Icons.history,
                        iconBg: CarePalette.cvBlueChip,
                        iconColor: CarePalette.cvBlueIcon,
                        onTap: () => _editPast(i),
                        trailing: IconButton(
                          tooltip: 'Delete history',
                          onPressed: () =>
                              MedicalStore.instance.removePastHistory(i),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: CarePalette.cvMuted,
                          ),
                        ),
                      ),
                const SizedBox(height: 4),
                CvPillButton(
                  current ? 'Add condition' : 'Add past history',
                  icon: Icons.add,
                  onTap: current ? _addCondition : () => _editPast(null),
                ),
              ],
            );
          },
        ),
      );
}

class AllergiesScreen extends StatelessWidget {
  const AllergiesScreen({super.key});

  @override
  Widget build(BuildContext context) => CvScaffold(
        title: 'Allergies',
        action: CvCircleButton(
          icon: Icons.add,
          tooltip: 'Add allergy',
          onTap: () => go(context, '/patient/allergies/add'),
        ),
        child: BlocBuilder<MedicalStore, MedicalState>(
          builder: (context, _) {
            final allergies = MedicalStore.instance.allergies;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CvSectionLabel('Known allergies'),
                if (allergies.isEmpty)
                  const CvListTile(
                    title: 'No allergies recorded',
                    subtitle: 'Your known allergies will appear here',
                    icon: Icons.health_and_safety_outlined,
                  ),
                for (var i = 0; i < allergies.length; i++)
                  CvListTile(
                    title: allergies[i].name,
                    subtitle: allergies[i].reaction.isEmpty
                        ? 'No reaction details added'
                        : allergies[i].reaction,
                    icon: Icons.warning_amber_rounded,
                    iconBg: allergies[i].severity == 'Severe'
                        ? const Color(0xFFFDE3E5)
                        : allergies[i].severity == 'Moderate'
                            ? const Color(0xFFFFF1D6)
                            : CarePalette.cvBgBottom,
                    iconColor: allergies[i].severity == 'Severe'
                        ? const Color(0xFFB52E3A)
                        : allergies[i].severity == 'Moderate'
                            ? const Color(0xFFB77700)
                            : CarePalette.cvTealDeep,
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: allergies[i].severity == 'Severe'
                            ? const Color(0xFFFDE3E5)
                            : allergies[i].severity == 'Moderate'
                                ? const Color(0xFFFFF1D6)
                                : CarePalette.cvBgBottom,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        allergies[i].severity,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: allergies[i].severity == 'Severe'
                              ? const Color(0xFFB52E3A)
                              : allergies[i].severity == 'Moderate'
                                  ? const Color(0xFFB77700)
                                  : CarePalette.cvTealDeep,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                CvPillButton(
                  'Add allergy',
                  icon: Icons.add,
                  onTap: () => go(context, '/patient/allergies/add'),
                ),
              ],
            );
          },
        ),
      );
}

class AddAllergyScreen extends StatefulWidget {
  const AddAllergyScreen({super.key});
  @override
  State<AddAllergyScreen> createState() => _AddAllergyScreenState();
}

class _AddAllergyScreenState extends State<AddAllergyScreen> {
  final name = TextEditingController(), reaction = TextEditingController();
  final _ui = ScreenStateCubit({'severity': 'Mild', 'type': 'Food'});
  String get severity => _ui.read<String>('severity');
  String get type => _ui.read<String>('type');
  @override
  void dispose() {
    name.dispose();
    reaction.dispose();
    _ui.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ScreenStateCubit, ScreenUiState>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) => CvScaffold(
      title: 'Add allergy',
      bottom: CvPillButton('Save allergy', icon: Icons.check, onTap: () {
        if (name.text.trim().isEmpty) {
          message(context, 'Enter an allergen first');
          return;
        }
        MedicalStore.instance
            .addAllergy(name.text.trim(), severity, reaction.text.trim());
        Navigator.pop(context);
      }),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CvField('Allergen',
            controller: name, hint: 'e.g. Peanuts, dust, penicillin'),
        const CvSectionLabel('Type'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in ['Food', 'Drug', 'Environmental', 'Other'])
            CvChip(t, selected: type == t, onTap: () => _ui.set('type', t))
        ]),
        const CvSectionLabel('Severity'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final s in ['Mild', 'Moderate', 'Severe'])
            CvChip(s,
                selected: severity == s, onTap: () => _ui.set('severity', s))
        ]),
        const SizedBox(height: 16),
        CvField('Reaction details',
            controller: reaction, hint: 'Describe the reaction', lines: 3),
      ]));
}

class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({super.key});
  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  final _ui = ScreenStateCubit({'current': true});
  bool get current => _ui.read<bool>('current');
  @override
  void dispose() {
    _ui.close();
    super.dispose();
  }

  Future<void> _addMedicine() async {
    var value = '';
    final result = await showDialog<String>(
        context: context,
        builder: (d) => AlertDialog(
              title: const Text('Add medication'),
              content: TextField(
                  onChanged: (v) => value = v,
                  decoration:
                      const InputDecoration(labelText: 'Medicine and dose')),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(d),
                    child: const Text('Cancel')),
                TextButton(
                    onPressed: () {
                      if (value.trim().isNotEmpty)
                        Navigator.pop(d, value.trim());
                    },
                    child: const Text('Add'))
              ],
            ));
    if (mounted && result != null) MedicalStore.instance.addMedication(result);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ScreenStateCubit, ScreenUiState>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  static const _palette = <({Color bg, Color fg})>[
    (bg: CarePalette.cvBlueChip, fg: CarePalette.cvBlueIcon),
    (bg: CarePalette.cvBgBottom, fg: CarePalette.cvTealDeep),
    (bg: Color(0xFFFFF1D6), fg: Color(0xFFB77700)),
  ];

  Widget _buildPage(BuildContext context) => CvScaffold(
      title: 'Medications',
      action: CvCircleButton(
          icon: Icons.add, tooltip: 'Add medication', onTap: _addMedicine),
      child: BlocBuilder<MedicalStore, MedicalState>(builder: (c, _) {
        final meds = MedicalStore.instance.medications;
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CvSegmented(
              labels: const ['Current', 'Prescriptions'],
              selected: current ? 0 : 1,
              onChanged: (i) => _ui.set('current', i == 0)),
          const CvSectionLabel('Latest medications'),
          for (var i = 0; i < meds.length; i++)
            if (current)
              CvListTile(
                  title: meds[i],
                  subtitle: 'Follow prescribing doctor instructions',
                  icon: Icons.medication_outlined,
                  iconBg: _palette[i % _palette.length].bg,
                  iconColor: _palette[i % _palette.length].fg,
                  trailing: IconButton(
                      tooltip: 'Delete medication',
                      onPressed: () =>
                          MedicalStore.instance.removeMedication(meds[i]),
                      icon: const Icon(Icons.delete_outline,
                          color: CarePalette.cvMuted)))
            else
              CvListTile(
                  title: meds[i],
                  subtitle: 'Prescription record',
                  icon: Icons.description_outlined,
                  iconBg: _palette[i % _palette.length].bg,
                  iconColor: _palette[i % _palette.length].fg),
          const CvSectionLabel('Prescriptions'),
          CvListTile(
              title: 'Prescription – Dr. Yara',
              subtitle: '02 Nov 2026',
              icon: Icons.description_outlined,
              onTap: () => go(context, '/documents/pdf')),
          const SizedBox(height: 4),
          CvPillButton('Add medication', onTap: _addMedicine, icon: Icons.add),
          const SizedBox(height: 12),
          CvPillButton('View all documents',
              onTap: () => go(context, '/documents'), secondary: true)
        ]);
      }));
}

class LabsScreen extends StatelessWidget {
  const LabsScreen({super.key});
  @override
  Widget build(BuildContext context) => CvScaffold(
      title: 'Labs & measurements',
      child: BlocBuilder<MedicalStore, MedicalState>(
          builder: (context, _) =>
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                IntrinsicHeight(
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      Expanded(
                          child: _mini(
                              'Glucose',
                              '96',
                              'mg/dL',
                              Icons.water_drop_outlined,
                              const Color(0xFFFDE3E5),
                              const Color(0xFFB52E3A))),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _mini(
                              'Blood pressure',
                              '120/80',
                              'mmHg',
                              Icons.monitor_heart_outlined,
                              CarePalette.cvBlueChip,
                              CarePalette.cvBlueIcon)),
                    ])),
                const SizedBox(height: 12),
                IntrinsicHeight(
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                      Expanded(
                          child: _mini(
                              'Weight',
                              MedicalStore.instance.weight.toStringAsFixed(1),
                              'kg',
                              Icons.monitor_weight_outlined,
                              CarePalette.cvBgBottom,
                              CarePalette.cvTealDeep)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _mini(
                              'Heart rate',
                              '72',
                              'bpm',
                              Icons.favorite_border,
                              const Color(0xFFFFF1D6),
                              const Color(0xFFB77700))),
                    ])),
                const CvSectionLabel('Lab reports'),
                CvListTile(
                    title: 'Complete Blood Count',
                    subtitle: '12 Nov 2026 · Normal',
                    icon: Icons.science_outlined,
                    iconBg: CarePalette.cvBlueChip,
                    iconColor: CarePalette.cvBlueIcon,
                    trailing: const CvTag('Normal'),
                    onTap: () => go(context, '/documents/pdf')),
                CvListTile(
                    title: 'Lipid panel',
                    subtitle: '07 Nov 2026 · Reviewed',
                    icon: Icons.science_outlined,
                    iconBg: const Color(0xFFFFF1D6),
                    iconColor: const Color(0xFFB77700),
                    trailing: const CvTag('Reviewed', tone: CvTone.amber),
                    onTap: () => go(context, '/documents/pdf')),
                const SizedBox(height: 4),
                CvPillButton('View all medical documents',
                    onTap: () => go(context, '/documents'))
              ])));
  Widget _mini(String title, String value, String unit, IconData icon, Color bg,
          Color fg) =>
      CvMetricCard(
          title: title,
          value: value,
          unit: unit,
          icon: icon,
          iconBg: bg,
          iconColor: fg);
}

class VisitsScreen extends StatefulWidget {
  const VisitsScreen({super.key});
  @override
  State<VisitsScreen> createState() => _VisitsScreenState();
}

class _VisitsScreenState extends State<VisitsScreen> {
  final _ui = ScreenStateCubit({'past': false});
  bool get past => _ui.read<bool>('past');
  @override
  void dispose() {
    _ui.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ScreenStateCubit, ScreenUiState>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) => CvScaffold(
      title: 'Visits',
      child: BlocBuilder<MedicalStore, MedicalState>(builder: (c, _) {
        final items = MedicalStore.instance.visits
            .where((v) => v.isPast == past)
            .toList();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CvSegmented(
              labels: const ['Upcoming', 'Past'],
              selected: past ? 1 : 0,
              onChanged: (i) => _ui.set('past', i == 1)),
          CvSectionLabel(past ? 'Past visits' : 'Upcoming visits'),
          for (final v in items)
            CvListTile(
                title: v.doctor,
                subtitle: '${v.specialty} · ${v.date}',
                icon: Icons.person_outline,
                iconBg: CarePalette.cvBlueChip,
                iconColor: CarePalette.cvBlueIcon,
                onTap: () {
                  context.read<ConsultationCubit>().openAppointment(v.doctor, {
                    'doctor': v.doctor,
                    'specialty': v.specialty,
                    'date': v.date,
                  });
                  go(context, '/consultation/visit-details');
                },
                trailing: IconButton(
                    tooltip: 'Remove visit',
                    icon: const Icon(Icons.delete_outline,
                        color: CarePalette.cvMuted),
                    onPressed: () => MedicalStore.instance.removeVisit(v))),
          if (items.isEmpty)
            CvListTile(
                title: past ? 'No past visits' : 'No upcoming visits',
                subtitle: 'Appointments saved on this device will appear here',
                icon: Icons.event_available),
          const SizedBox(height: 4),
          if (!past)
            CvPillButton('Find a doctor & book',
                icon: Icons.add,
                onTap: () => go(context, '/patient/visits/book')),
          const SizedBox(height: 12),
          CvPillButton('Your medical documents',
              onTap: () => go(context, '/documents'), secondary: true)
        ]);
      }));
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) => AppShell(
        title: 'Notifications',
        bottom: const PatientTabs(selected: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    CarePalette.navy,
                    CarePalette.teal,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      color: Colors.white,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Stay up to date',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Your health updates and reminders',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Today
            const SectionTitle('Today'),

            _NotificationCard(
              title: 'Your report is ready',
              subtitle: 'CBC lab result is now available',
              time: 'Today',
              icon: Icons.description_outlined,
              iconColor: CarePalette.navy,
              iconBackground: CarePalette.blueTint,
              unread: true,
              onTap: () => go(context, '/documents/pdf'),
            ),

            _NotificationCard(
              title: 'New prescription added',
              subtitle: 'A prescription has been added to your record',
              time: 'Today',
              icon: Icons.medication_outlined,
              iconColor: CarePalette.teal,
              iconBackground: CarePalette.mint,
              unread: true,
              onTap: () => go(context, '/patient/medications'),
            ),

            // Earlier
            const SectionTitle('Earlier'),

            _NotificationCard(
              title: 'Lab results ready',
              subtitle: 'Your lipid panel is available',
              time: 'Earlier',
              icon: Icons.science_outlined,
              iconColor: const Color(0xFF8064B5),
              iconBackground: const Color(0xFFF0EBF8),
              onTap: () => go(context, '/patient/labs'),
            ),

            _NotificationCard(
              title: 'Document uploaded',
              subtitle: 'Your recent medical file was saved',
              time: 'Earlier',
              icon: Icons.folder_outlined,
              iconColor: const Color(0xFFB47A35),
              iconBackground: const Color(0xFFFFF2E3),
              onTap: () => go(context, '/documents'),
            ),

            const SizedBox(height: 12),
          ],
        ),
      );
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    this.unread = false,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final bool unread;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 11),
      elevation: 0,
      color: unread ? Colors.white : const Color(0xFFFAFCFD),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: unread ? CarePalette.blueTint : CarePalette.line,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: CarePalette.ink,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (unread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: CarePalette.teal,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: CarePalette.muted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      time,
                      style: const TextStyle(
                        color: CarePalette.hint,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_right,
                color: CarePalette.hint,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
            color: Color(0xFFC9D7F8), shape: BoxShape.circle),
        child: Text(MedicalStore.instance.initials,
            style: TextStyle(
                fontSize: size * 0.36,
                fontWeight: FontWeight.w500,
                color: CarePalette.cvInk)),
      );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) => CvScaffold(
      title: 'Profile',
      child: BlocBuilder<MedicalStore, MedicalState>(
          builder: (c, _) => Column(children: [
                const SizedBox(height: 8),
                const _ProfileAvatar(size: 88),
                const SizedBox(height: 14),
                Text(MedicalStore.instance.patientName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                        color: CarePalette.cvInk)),
                const SizedBox(height: 4),
                const Text('Personal account',
                    style: TextStyle(fontSize: 14, color: CarePalette.cvMuted)),
                const SizedBox(height: 22),
                CvListTile(
                    title: 'Personal information',
                    subtitle: 'Name, birthday, contact',
                    icon: Icons.person_outline,
                    iconBg: CarePalette.cvBlueChip,
                    iconColor: CarePalette.cvBlueIcon,
                    onTap: () => go(context, '/patient/profile/edit')),
                CvListTile(
                    title: 'Medical ID',
                    subtitle: 'Your personal medical identification card',
                    icon: Icons.badge_outlined,
                    onTap: () => go(context, '/patient/medical-id')),
                CvListTile(
                    title: 'Allergy assistant (demo)',
                    subtitle: 'Ask sample questions about allergies',
                    icon: Icons.chat_bubble_outline,
                    iconBg: CarePalette.cvBlueChip,
                    iconColor: CarePalette.cvBlueIcon,
                    onTap: () => go(context, '/extras/assistant')),
                CvListTile(
                    title: 'Emergency medical card',
                    subtitle: 'Blood type, allergies and contacts',
                    icon: Icons.emergency_outlined,
                    iconBg: const Color(0xFFFDE3E5),
                    iconColor: const Color(0xFFB52E3A),
                    onTap: () => go(context, '/extras/emergency-card')),
                CvListTile(
                    title: 'Lock screen preview',
                    subtitle: 'Preview your emergency card in the app',
                    icon: Icons.lock_outline,
                    onTap: () =>
                        go(context, '/extras/emergency-card/lock-preview')),
                CvListTile(
                    title: 'New screens gallery',
                    subtitle: 'Preview all added extras screens (demo)',
                    icon: Icons.grid_view,
                    iconBg: const Color(0xFFFFF1D6),
                    iconColor: const Color(0xFFB77700),
                    onTap: () => go(context, '/extras/gallery')),
                CvListTile(
                    title: 'Security & connected doctors',
                    subtitle: 'Manage doctor access',
                    icon: Icons.shield_outlined,
                    iconBg: const Color(0xFFDDF5EA),
                    iconColor: const Color(0xFF1E8E5E),
                    onTap: () => go(context, '/documents/access')),
                CvListTile(
                    title: 'Biometric security',
                    subtitle: 'Enable or disable device authentication',
                    icon: Icons.fingerprint,
                    iconBg: const Color(0xFFDDF5EA),
                    iconColor: const Color(0xFF1E8E5E),
                    onTap: () async {
                      final auth = context.read<AuthCubit>();
                      final enabled = await auth.biometricEnabled;
                      if (!context.mounted) return;
                      if (enabled) {
                        await auth.disableBiometrics();
                        if (context.mounted)
                          message(context, 'Biometric unlock disabled');
                      } else {
                        final ok = await auth.enableBiometrics();
                        if (context.mounted)
                          message(
                              context,
                              ok
                                  ? 'Biometric unlock enabled'
                                  : auth.biometricError);
                      }
                    }),
                CvListTile(
                    title: 'Notifications',
                    subtitle: 'Updates and reminders',
                    icon: Icons.notifications_none,
                    iconBg: const Color(0xFFFFF1D6),
                    iconColor: const Color(0xFFB77700),
                    onTap: () => go(context, '/patient/notifications')),
                CvListTile(
                    title: 'Log out',
                    icon: Icons.logout,
                    iconBg: const Color(0xFFFDE3E5),
                    iconColor: const Color(0xFFB52E3A),
                    onTap: () => go(context, '/patient/logout'))
              ])));
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final name =
      TextEditingController(text: MedicalStore.instance.patientName);
  late final phone = TextEditingController(text: MedicalStore.instance.phone);
  late final height =
      TextEditingController(text: '${MedicalStore.instance.height.toInt()}');
  late final weight =
      TextEditingController(text: '${MedicalStore.instance.weight.toInt()}');
  late final dob = TextEditingController(text: MedicalStore.instance.birthDate);
  @override
  void dispose() {
    for (final c in [name, phone, height, weight, dob]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CvScaffold(
      title: 'Edit profile',
      bottom: CvPillButton('Save changes', onTap: () {
        if (name.text.trim().isEmpty) {
          message(context, 'Please enter your name');
          return;
        }
        MedicalStore.instance.saveProfile(
            name.text.trim(),
            phone.text.trim(),
            double.tryParse(height.text) ?? MedicalStore.instance.height,
            double.tryParse(weight.text) ?? MedicalStore.instance.weight,
            dob: dob.text.trim());
        Navigator.pop(context);
      }),
      child: Column(children: [
        const SizedBox(height: 4),
        const _ProfileAvatar(size: 88),
        const SizedBox(height: 22),
        CvField('Full name', controller: name),
        CvField('Date of birth', controller: dob, hint: 'YYYY-MM-DD'),
        CvField('Phone number',
            controller: phone, keyboardType: TextInputType.phone),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: CvField('Height (cm)',
                  controller: height, keyboardType: TextInputType.number)),
          const SizedBox(width: 12),
          Expanded(
              child: CvField('Weight (kg)',
                  controller: weight, keyboardType: TextInputType.number)),
        ]),
      ]));
}

class LogoutScreen extends StatelessWidget {
  const LogoutScreen({super.key});
  @override
  Widget build(BuildContext context) => CvScaffold(
      title: 'Log out',
      scroll: false,
      bottom: Column(mainAxisSize: MainAxisSize.min, children: [
        CvPillButton('Log out', danger: true, onTap: () async {
          await context.read<AuthCubit>().signOut();
          if (context.mounted) {
            Navigator.of(context).pushNamedAndRemoveUntil('/', (r) => false);
          }
        }),
        const SizedBox(height: 12),
        CvPillButton('Cancel',
            secondary: true, onTap: () => Navigator.pop(context))
      ]),
      child: Center(
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                    width: 94,
                    height: 94,
                    decoration: const BoxDecoration(
                        color: Color(0xFFFDE3E5), shape: BoxShape.circle),
                    child: const Icon(Icons.logout,
                        size: 42, color: Color(0xFFB52E3A))),
                const SizedBox(height: 22),
                const Text('Log out of CareVault?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: CarePalette.cvInk)),
                const SizedBox(height: 12),
                const Text(
                    'You will need to sign in again to access your medical records.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14, height: 1.5, color: CarePalette.cvMuted)),
              ]))));
}
