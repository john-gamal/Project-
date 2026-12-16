import '../../core/care_palette.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CarePalette.wash,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              CarePalette.canvas,
              CarePalette.wash,
              CarePalette.mint,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 3),
              Image.asset(
                'assets/images/splash.png',
                width: 154,
                height: 154,
                fit: BoxFit.contain,
                semanticLabel: 'CareVault',
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 154,
                    height: 154,
                    decoration: const BoxDecoration(
                      color: CarePalette.mint,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.health_and_safety_rounded,
                      size: 88,
                      color: CarePalette.teal,
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'CareVault',
                style: TextStyle(
                  color: CarePalette.ink,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Your health, all in one place',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: CarePalette.muted,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(flex: 3),
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  color: CarePalette.teal,
                  strokeWidth: 2.6,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Keeping your health close',
                style: TextStyle(
                  color: CarePalette.muted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }
}
