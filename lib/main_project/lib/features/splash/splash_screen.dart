import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2EEFA),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF7F7FC),
              Color(0xFFEEEAF9),
              Color(0xFFE4DAF5),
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
                semanticLabel: 'MediCore',
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 154,
                    height: 154,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE7E0F7),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.health_and_safety_rounded,
                      size: 88,
                      color: Color(0xFF7F69C9),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'MediCore',
                style: TextStyle(
                  color: Color(0xFF25223B),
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
                  color: Color(0xFF787389),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(flex: 3),
              const SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  color: Color(0xFF7F69C9),
                  strokeWidth: 2.6,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Keeping your health close',
                style: TextStyle(
                  color: Color(0xFF8D849D),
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
