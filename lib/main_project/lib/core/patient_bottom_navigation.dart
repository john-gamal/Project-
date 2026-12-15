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
        extendBody: true,
        body: child,
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xE6FFFFFF),
                borderRadius: BorderRadius.circular(36),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x2E17877F),
                    blurRadius: 24,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (var i = 0; i < destinations.length; i++)
                      Tooltip(
                        message: destinations[i].label,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            if (i == selected &&
                                route == destinations[i].path) {
                              return;
                            }
                            Navigator.of(context).pushNamedAndRemoveUntil(
                              destinations[i].path,
                              (route) => false,
                            );
                          },
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: i == selected
                                  ? CarePalette.cvBgBottom
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              i == selected
                                  ? destinations[i].active
                                  : destinations[i].icon,
                              size: 22,
                              color: CarePalette.cvInk,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
