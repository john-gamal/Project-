import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Tappable chip with a 44px minimum touch target.
class TapChip extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final bool selected;
  final VoidCallback? onTap;
  const TapChip(this.text,
      {super.key,
      this.bg = Colors.white,
      this.fg = AppColors.ink,
      this.selected = false,
      this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap ?? () {},
      child: Container(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : bg,
          borderRadius: BorderRadius.circular(22),
        ),
        // Center(widthFactor: 1) keeps the chip as wide as its text
        // (Container.alignment would stretch it to full width).
        child: Center(
          widthFactor: 1,
          child: Text(text,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : fg)),
        ),
      ),
    );
  }
}
