import '../core/care_palette.dart';
import '../core/screen_state_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import '../data/auth_cubit.dart';
import 'package:firebase_auth/firebase_auth.dart';

class QuickUnlockScreen extends StatefulWidget {
  const QuickUnlockScreen({super.key});

  @override
  State<QuickUnlockScreen> createState() => _QuickUnlockScreenState();
}

class _QuickUnlockScreenState extends State<QuickUnlockScreen> {
  final _ui = ScreenStateCubit(
      {'useFace': true, 'failed': false, 'errorMessage': null});
  bool get useFace => _ui.read<bool>('useFace');
  bool get failed => _ui.read<bool>('failed');
  String? get errorMessage => _ui.read<String?>('errorMessage');
  @override
  void dispose() {
    _ui.close();
    super.dispose();
  }

  bool _authenticating = false;
  Future<void> authenticate({bool deviceCredential = false}) async {
    if (_authenticating) return;

    _authenticating = true;

    final authCubit = context.read<AuthCubit>();

    try {
      final success = await authCubit.authenticateBiometric(
        allowDeviceCredential: deviceCredential,
      );

      if (!mounted) return;

      if (success && FirebaseAuth.instance.currentUser == null) {
        await authCubit.signOut();

        if (!mounted) return;

        Navigator.of(context).pushNamedAndRemoveUntil(
          '/',
          (_) => false,
        );

        return;
      }

      _ui.change({
        'failed': !success,
        'errorMessage': success ? null : authCubit.biometricError,
      });

      if (success) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          authCubit.role == 'doctor' ? '/doctor/home' : '/patient/home',
          (_) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;

      _ui.change({
        'failed': true,
        'errorMessage': e.toString(),
      });
    } finally {
      _authenticating = false;
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ScreenStateCubit, ScreenUiState>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) {
    const grey = CarePalette.muted;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [CarePalette.canvas, CarePalette.mint, CarePalette.mint],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 22),
                const Text(
                  'Quick unlock',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 112,
                              height: 112,
                              decoration: const BoxDecoration(
                                color: CarePalette.blueTint,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                useFace
                                    ? Icons.face_unlock_outlined
                                    : Icons.fingerprint,
                                size: 48,
                                color: CarePalette.navy,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            useFace
                                ? 'Unlock with Face ID'
                                : 'Unlock with Fingerprint',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                              color: CarePalette.navy,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            useFace
                                ? 'Use your face or fingerprint to open CareVault. Your credentials stay encrypted on this device.'
                                : 'Use your fingerprint to open CareVault. Your credentials stay encrypted on this device.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 11,
                                color: CarePalette.muted,
                                height: 1.5),
                          ),
                          if (failed) ...[
                            const SizedBox(height: 10),
                            Text(
                              errorMessage ??
                                  "We couldn't verify it's you. Please try again.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 11, color: Color(0xFFD62839)),
                            ),
                          ],
                          const SizedBox(height: 16),
                          Container(
                            height: 46,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _ui.change(
                                        {'useFace': true, 'failed': false}),
                                    child: Container(
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: useFace
                                            ? CarePalette.navy
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        'Face ID',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: useFace ? Colors.white : grey,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () => _ui.change(
                                        {'useFace': false, 'failed': false}),
                                    child: Container(
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: !useFace
                                            ? CarePalette.navy
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        'Fingerprint',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: !useFace ? Colors.white : grey,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: () => authenticate(),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              height: 52,
                              decoration: BoxDecoration(
                                color: CarePalette.navy,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (!failed) ...[
                                    Icon(
                                      useFace
                                          ? Icons.face_unlock_outlined
                                          : Icons.fingerprint,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Text(
                                    failed
                                        ? 'Try again'
                                        : (useFace
                                            ? 'Use Face ID'
                                            : 'Use Fingerprint'),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Center(
                            child: GestureDetector(
                              onTap: () => authenticate(deviceCredential: true),
                              child: const Text(
                                'Use device PIN / password instead',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: CarePalette.navy,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                TextButton(
                    onPressed: () async {
                      if (_authenticating) return;
                      await context.read<AuthCubit>().signOut();
                      if (context.mounted)
                        Navigator.pushNamedAndRemoveUntil(
                            context, '/', (_) => false);
                    },
                    child: const Text('Sign out / switch account')),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline, size: 12, color: grey),
                    SizedBox(width: 6),
                    Text(
                      'Secured with encrypted local storage',
                      style: TextStyle(fontSize: 10, color: grey),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
