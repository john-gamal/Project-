import '../../../core/care_palette.dart';
import 'package:flutter/material.dart';

enum AppTab {
  home('Home', '/patient/home', Icons.home_outlined, Icons.home),
  records('Records', '/patient/records', Icons.folder_outlined, Icons.folder),
  visits('Visits', '/patient/visits', Icons.calendar_today_outlined,
      Icons.calendar_today),
  assistant('Assistant', '/extras/assistant', Icons.chat_bubble_outline,
      Icons.chat_bubble),
  alerts('Alerts', '/patient/notifications', Icons.notifications_none,
      Icons.notifications),
  profile('Profile', '/patient/profile', Icons.person_outline, Icons.person);

  const AppTab(this.label, this.route, this.icon, this.activeIcon);
  final String label, route;
  final IconData icon, activeIcon;
}

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.current, required this.onTap});
  final AppTab current;
  final ValueChanged<AppTab> onTap;

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: NavigationBar(
              height: 64,
              backgroundColor: Colors.white,
              indicatorColor: CarePalette.mint,
              selectedIndex: AppTab.values.indexOf(current),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) => onTap(AppTab.values[index]),
              destinations: [
                for (final tab in AppTab.values)
                  NavigationDestination(
                      icon: Icon(tab.icon, size: 21),
                      selectedIcon: Icon(tab.activeIcon, size: 21),
                      label: tab.label)
              ],
            ),
          ),
        ),
      );
}
