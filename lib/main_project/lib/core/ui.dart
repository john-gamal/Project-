import 'care_palette.dart';
import 'package:flutter/material.dart';

const ink = CarePalette.ink;
const lavender = CarePalette.mint;
const blue = CarePalette.navy;
const softBlue = CarePalette.blueTint;
const muted = CarePalette.muted;

void go(BuildContext context, String route,
    {Object? arguments, bool replace = false}) {
  if (replace) {
    Navigator.of(context).pushReplacementNamed(route, arguments: arguments);
  } else {
    Navigator.of(context).pushNamed(route, arguments: arguments);
  }
}

void message(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

class AppShell extends StatelessWidget {
  const AppShell(
      {super.key,
      required this.title,
      required this.child,
      this.actions,
      this.bottom,
      this.back = true,
      this.scroll = true});
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? bottom;
  final bool back, scroll;
  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: CarePalette.canvas,
      appBar: AppBar(
        backgroundColor: CarePalette.canvas,
        elevation: 0,
        automaticallyImplyLeading: back,
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w800, fontSize: 18, color: ink)),
        actions: actions,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [CarePalette.canvas, CarePalette.wash],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter)),
        child: SafeArea(
            child: scroll
                ? SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    child: child)
                : child),
      ),
      bottomNavigationBar: null);
}

class TileCard extends StatelessWidget {
  const TileCard(
      {super.key,
      required this.title,
      this.subtitle,
      required this.icon,
      this.color = softBlue,
      this.trailing,
      this.onTap});
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final Widget? trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: CarePalette.line)),
      child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: color, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: blue, size: 21)),
          title: Text(title,
              style:
                  const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          subtitle: subtitle == null
              ? null
              : Text(subtitle!,
                  style: const TextStyle(fontSize: 12, color: muted)),
          trailing: trailing ??
              const Icon(Icons.chevron_right, size: 18, color: muted),
          onTap: onTap));
}

class ActionPill extends StatelessWidget {
  const ActionPill(this.label,
      {super.key,
      required this.onTap,
      this.secondary = false,
      this.icon,
      this.enabled = true});
  final String label;
  final VoidCallback onTap;
  final bool secondary, enabled;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
          onPressed: enabled ? onTap : null,
          icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 18),
          label: Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: secondary ? Colors.white : CarePalette.navy,
              foregroundColor: secondary ? ink : Colors.white,
              side: secondary
                  ? const BorderSide(color: CarePalette.line)
                  : BorderSide.none,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)))));
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Row(children: [
        Expanded(
            child: Text(text,
                style: const TextStyle(
                    fontSize: 17, fontWeight: FontWeight.w700))),
        if (trailing != null) trailing!
      ]));
}

class InputField extends StatelessWidget {
  const InputField(this.label,
      {super.key,
      this.controller,
      this.hint,
      this.lines = 1,
      this.keyboardType});
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final int lines;
  final TextInputType? keyboardType;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 7),
        TextField(
            controller: controller,
            maxLines: lines,
            keyboardType: keyboardType,
            decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: muted, fontSize: 14),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                border: OutlineInputBorder(
                    borderSide: const BorderSide(color: CarePalette.line),
                    borderRadius: BorderRadius.circular(13))))
      ]));
}

class StatusTag extends StatelessWidget {
  const StatusTag(this.label,
      {super.key, this.color = const Color(0xFF198B59)});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
          color: color.withOpacity(.10),
          borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.w700)));
}

class PatientTabs extends StatelessWidget {
  const PatientTabs({super.key, required this.selected});
  final int selected;
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
