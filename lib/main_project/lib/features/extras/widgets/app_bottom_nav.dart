import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Patient tabs (UX Fix: 5 named tabs, only one active).
/// To match the old 4-icon mockup, delete `records` from this enum.
enum AppTab {
  home('Home', Icons.home_outlined, Icons.home_rounded),
  records('Records', Icons.description_outlined, Icons.description),
  visits('Visits', Icons.calendar_today_outlined, Icons.calendar_today),
  assistant('Assistant', Icons.chat_bubble_outline, Icons.chat_bubble),
  profile('Profile', Icons.person_outline, Icons.person);

  final String label;
  final IconData icon;
  final IconData activeIcon;
  const AppTab(this.label, this.icon, this.activeIcon);
}

/// Floating pill bottom navigation.
class AppBottomNav extends StatelessWidget {
  final AppTab current;
  final ValueChanged<AppTab> onTap;
  const AppBottomNav({super.key, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F2FE),
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1A5B3FB0), blurRadius: 16, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          for (final tab in AppTab.values)
            Expanded(child: _item(tab, tab == current)),
        ],
      ),
    );
  }

  Widget _item(AppTab tab, bool selected) {
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => onTap(tab),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 30,
                decoration: BoxDecoration(
                  color: selected ? AppColors.purpleSoft : Colors.transparent,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(selected ? tab.activeIcon : tab.icon,
                    size: 20,
                    color: selected ? AppColors.ink : AppColors.muted),
              ),
              const SizedBox(height: 2),
              Text(tab.label,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? AppColors.ink : AppColors.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
