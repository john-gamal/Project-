import 'care_palette.dart';
import 'package:flutter/material.dart';

class PatientNavigationFrame extends StatelessWidget {
  const PatientNavigationFrame(
      {super.key, required this.child, required this.route});

  final Widget child;
  final String route;

  static const destinations =
      <({String label, String path, IconData icon, IconData active})>[
    (
      label: 'Home',
      path: '/patient/home',
      icon: Icons.home_outlined,
      active: Icons.home
    ),
    (
      label: 'Records',
      path: '/patient/records',
      icon: Icons.folder_outlined,
      active: Icons.folder
    ),
    (
      label: 'Visits',
      path: '/patient/visits',
      icon: Icons.calendar_today_outlined,
      active: Icons.calendar_today
    ),
    (
      label: 'Assistant',
      path: '/extras/assistant',
      icon: Icons.chat_bubble_outline,
      active: Icons.chat_bubble
    ),
    (
      label: 'Alerts',
      path: '/patient/notifications',
      icon: Icons.notifications_none,
      active: Icons.notifications
    ),
    (
      label: 'Profile',
      path: '/patient/profile',
      icon: Icons.person_outline,
      active: Icons.person
    ),
  ];

  int get selected {
    if (route == '/patient/home') return 0;
    if (route.startsWith('/patient/records') ||
        route.startsWith('/patient/history') ||
        route.startsWith('/patient/allergies') ||
        route.startsWith('/patient/medications') ||
        route.startsWith('/patient/labs') ||
        route.startsWith('/documents')) return 1;
    if (route.startsWith('/patient/visits') ||
        route.startsWith('/consultation/')) return 2;
    if (route.startsWith('/extras/assistant')) return 3;
    if (route.startsWith('/patient/notifications')) return 4;
    if (route.startsWith('/patient/profile') ||
        route == '/patient/medical-id' ||
        route.startsWith('/extras/emergency-card') ||
        route.startsWith('/extras/gallery')) return 5;
    return 0;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: CarePalette.canvas,
        body: child,
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: CarePalette.navy.withOpacity(0.10),
                    blurRadius: 18,
                    spreadRadius: 1,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: NavigationBar(
                  height: 64,
                  backgroundColor: Colors.white,
                  surfaceTintColor: Colors.transparent,
                  indicatorColor: CarePalette.mint,
                  elevation: 0,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  selectedIndex: selected,
                  onDestinationSelected: (index) {
                    if (index == selected &&
                        route == destinations[index].path) {
                      return;
                    }

                    Navigator.of(context).pushNamedAndRemoveUntil(
                      destinations[index].path,
                      (route) => false,
                    );
                  },
                  destinations: [
                    for (final tab in destinations)
                      NavigationDestination(
                        icon: Icon(tab.icon),
                        selectedIcon: Icon(tab.active),
                        label: tab.label,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
