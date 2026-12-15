import 'package:flutter/material.dart';
import 'care_palette.dart';

class DoctorNavigationFrame extends StatelessWidget {
  const DoctorNavigationFrame({
    super.key,
    required this.child,
    required this.route,
  });

  final Widget child;
  final String route;

  static const destinations = [
    (
      path: '/doctor/home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
    ),
    (
      path: '/doctor/patients',
      icon: Icons.folder_outlined,
      activeIcon: Icons.folder,
    ),
    (
      path: '/doctor/schedule',
      icon: Icons.calendar_today_outlined,
      activeIcon: Icons.calendar_today,
    ),
    (
      path: '/doctor/profile',
      icon: Icons.person_outline,
      activeIcon: Icons.person,
    ),
  ];

  int get selectedIndex {
    if (route == '/doctor/patients') return 1;
    if (route == '/doctor/schedule') return 2;
    if (route == '/doctor/profile') return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: child,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
          child: Material(
            color: Colors.white,
            elevation: 12,
            shadowColor: CarePalette.navy.withOpacity(0.13),
            shape: const StadiumBorder(),
            child: SizedBox(
              height: 62,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  destinations.length,
                  (index) {
                    final item = destinations[index];
                    final isSelected = selectedIndex == index;

                    return Expanded(
                      child: InkWell(
                        onTap: () {
                          if (isSelected) return;

                          Navigator.of(context).pushNamedAndRemoveUntil(
                            item.path,
                            (route) => false,
                          );
                        },
                        customBorder: const CircleBorder(),
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? CarePalette.mint
                                  : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isSelected ? item.activeIcon : item.icon,
                              size: 24,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
