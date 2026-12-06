import '../core/care_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import '../features/patient/patient_screens.dart';
import '../data/auth_cubit.dart';

class EnableFaceIdScreen extends StatelessWidget {
  const EnableFaceIdScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [CarePalette.wash, CarePalette.mint, CarePalette.mint],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: const BoxDecoration(
                            color: CarePalette.blueTint,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.radio_button_checked,
                            size: 30,
                            color: CarePalette.navy,
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Enable Face ID?',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: CarePalette.navy,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Sign in faster next time. Your credentials stay encrypted on this device. You can change this later in Security.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 11,
                              color: CarePalette.muted,
                              height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
                InkWell(
                  onTap: () async {
                    final ok =
                        await context.read<AuthCubit>().enableBiometrics();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(ok
                              ? 'Biometric unlock enabled'
                              : context.read<AuthCubit>().biometricError)));
                      Navigator.of(context).pushNamedAndRemoveUntil(
                          context.read<AuthCubit>().role == 'doctor'
                              ? '/doctor/home'
                              : '/patient/home',
                          (_) => false);
                    }
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: CarePalette.navy,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'Enable Face ID',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                        context.read<AuthCubit>().role == 'doctor'
                            ? '/doctor/home'
                            : '/patient/home',
                        (_) => false);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'Not now',
                      style: TextStyle(
                        color: CarePalette.navy,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
