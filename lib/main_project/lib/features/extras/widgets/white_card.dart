import 'package:flutter/material.dart';

class WhiteCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  const WhiteCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16),
      this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(22)),
      child: child,
    );
  }
}
