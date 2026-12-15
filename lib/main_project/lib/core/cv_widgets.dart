import 'package:flutter/material.dart';
import 'care_palette.dart';

/// مكونات مشتركة بستايل CareVault demo (Presentation فقط، مفيهاش logic).

/// دايرة بيضا 44 (زرار back / إجراء في الهيدر)
class CvCircleButton extends StatelessWidget {
  const CvCircleButton(
      {super.key, required this.icon, required this.onTap, this.tooltip});
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
        message: tooltip ?? '',
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
            child: Icon(icon, size: 22, color: CarePalette.cvInk),
          ),
        ),
      );
}

/// صفحة داخلية: خلفية gradient + هيدر (back / عنوان في النص / إجراء اختياري)
class CvScaffold extends StatelessWidget {
  const CvScaffold({
    super.key,
    required this.title,
    required this.child,
    this.action,
    this.showBack = true,
    this.scroll = true,
    this.bottom,
  });
  final String title;
  final Widget child;
  final Widget? action;
  final Widget? bottom;
  final bool showBack, scroll;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: CarePalette.canvas,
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
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                  child: Row(
                    children: [
                      (showBack && Navigator.of(context).canPop())
                          ? CvCircleButton(
                              icon: Icons.chevron_left_rounded,
                              tooltip: 'Back',
                              onTap: () => Navigator.maybePop(context))
                          : const SizedBox(width: 44),
                      Expanded(
                        child: Text(
                          title,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: CarePalette.cvInk),
                        ),
                      ),
                      action ?? const SizedBox(width: 44),
                    ],
                  ),
                ),
                Expanded(
                  child: scroll
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                          child: child)
                      : child,
                ),
                if (bottom != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: bottom,
                  ),
              ],
            ),
          ),
        ),
      );
}

/// عنوان قسم صغير رمادي ("Chronic conditions")
class CvSectionLabel extends StatelessWidget {
  const CvSectionLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 10),
        child: Text(text,
            style: const TextStyle(fontSize: 14, color: CarePalette.cvMuted)),
      );
}

/// كارت أبيض radius 24 بظل teal خفيف
class CvCard extends StatelessWidget {
  const CvCard(
      {super.key,
      required this.child,
      this.onTap,
      this.color = Colors.white,
      this.bottom = 12});
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final double bottom;

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: bottom),
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(24),
          shadowColor: const Color(0x1417877F),
          elevation: 3,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(24),
            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      );
}

/// صف جوه كارت: دايرة أيقونة 44 + عنوان + سطر ثانوي + trailing
class CvListTile extends StatelessWidget {
  const CvListTile({
    super.key,
    required this.title,
    required this.icon,
    this.subtitle,
    this.iconBg = CarePalette.cvBgBottom,
    this.iconColor = CarePalette.cvTealDeep,
    this.trailing,
    this.onTap,
  });
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color iconBg, iconColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => CvCard(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 22, color: iconColor),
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
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(subtitle!,
                        style: const TextStyle(
                            fontSize: 13, color: CarePalette.cvMuted)),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      );
}

/// زرار pill ارتفاع 56 (أساسي كحلي / ثانوي أبيض)
class CvPillButton extends StatelessWidget {
  const CvPillButton(this.label,
      {super.key,
      required this.onTap,
      this.secondary = false,
      this.icon,
      this.enabled = true,
      this.danger = false});
  final String label;
  final VoidCallback onTap;
  final bool secondary, enabled, danger;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: enabled ? onTap : null,
          icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 20),
          label: Text(label,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: danger
                ? const Color(0xFFEF5560)
                : secondary
                    ? Colors.white
                    : CarePalette.cvPrimary,
            foregroundColor: secondary ? CarePalette.cvInk : Colors.white,
            disabledBackgroundColor: const Color(0xFFD6E1E7),
            shape: const StadiumBorder(),
          ),
        ),
      );
}

enum CvTone { green, amber, red, blue }

/// Tag صغير (Active / Severe / Normal ...)
class CvTag extends StatelessWidget {
  const CvTag(this.label, {super.key, this.tone = CvTone.green});
  final String label;
  final CvTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      CvTone.green => (const Color(0xFFDDF5EA), const Color(0xFF1E8E5E)),
      CvTone.amber => (const Color(0xFFFFF1D6), const Color(0xFFB77700)),
      CvTone.red => (const Color(0xFFFDE3E5), const Color(0xFFB52E3A)),
      CvTone.blue => (CarePalette.cvBlueChip, CarePalette.cvBlueIcon),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(100)),
      child: Text(label,
          style:
              TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: fg)),
    );
  }
}

/// تبويبين/أكتر على شكل pill (Current | Prescriptions)
class CvSegmented extends StatelessWidget {
  const CvSegmented(
      {super.key,
      required this.labels,
      required this.selected,
      required this.onChanged});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(100)),
        child: Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: Container(
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == selected
                          ? CarePalette.cvPrimary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: i == selected ? Colors.white : CarePalette.cvInk,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

/// Chip اختيار صغير (Food / Drug / Mild ...)
class CvChip extends StatelessWidget {
  const CvChip(this.label,
      {super.key, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? CarePalette.cvPrimary : Colors.white,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: selected ? Colors.white : CarePalette.cvInk)),
        ),
      );
}

/// حقل إدخال أبيض radius 20 والـ label صغير فوق القيمة
class CvField extends StatelessWidget {
  const CvField(this.label,
      {super.key,
      this.controller,
      this.hint,
      this.lines = 1,
      this.keyboardType,
      this.onChanged});
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final int lines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style:
                    const TextStyle(fontSize: 12, color: CarePalette.cvMuted)),
            TextField(
              controller: controller,
              onChanged: onChanged,
              maxLines: lines,
              keyboardType: keyboardType,
              style: const TextStyle(fontSize: 16, color: CarePalette.cvInk),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: hint,
                hintStyle:
                    const TextStyle(fontSize: 15, color: CarePalette.cvMuted),
                contentPadding: const EdgeInsets.only(top: 4),
              ),
            ),
          ],
        ),
      );
}

/// كارت قياس (Glucose 96 mg/dL)
class CvMetricCard extends StatelessWidget {
  const CvMetricCard(
      {super.key,
      required this.title,
      required this.value,
      required this.unit,
      required this.icon,
      required this.iconBg,
      required this.iconColor});
  final String title, value, unit;
  final IconData icon;
  final Color iconBg, iconColor;

  @override
  Widget build(BuildContext context) => CvCard(
        bottom: 0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration:
                      BoxDecoration(color: iconBg, shape: BoxShape.circle),
                  child: Icon(icon, size: 17, color: iconColor),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14,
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
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: CarePalette.cvInk),
                children: [
                  TextSpan(
                    text: '  $unit',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: CarePalette.cvMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
