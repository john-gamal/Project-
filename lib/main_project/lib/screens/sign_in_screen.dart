import '../core/care_palette.dart';
import '../core/screen_state_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'create_account_screen.dart';
import 'doctor_registration_screen.dart';
import 'forgot_password_screen.dart';
import '../features/patient/patient_screens.dart';
import '../data/auth_cubit.dart';
import 'doctor_sign_in_screen.dart';
import 'quick_unlock_screen.dart';

class SignInScreen extends StatefulWidget {
  final bool isPatient;
  const SignInScreen({super.key, this.isPatient = true});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  late bool isPatient = widget.isPatient;
  bool obscurePassword = true;
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final _ui = ScreenStateCubit({'attemptsLeft': 3, 'showError': false});
  int get attemptsLeft => _ui.read<int>('attemptsLeft');
  bool get showError => _ui.read<bool>('showError');

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    _ui.close();
    super.dispose();
  }

  void toggleRole() {
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const DoctorSignInScreen()));
  }

  Future<void> signIn() async {
    final ok = await context.read<AuthCubit>().signIn(
        emailController.text.trim(),
        passwordController.text,
        widget.isPatient ? 'patient' : 'doctor');
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pushNamedAndRemoveUntil(
          widget.isPatient ? '/patient/home' : '/doctor/home', (_) => false);
      return;
    }
    _ui.change(
        {'attemptsLeft': (attemptsLeft - 1).clamp(0, 3), 'showError': true});
  }

  Future<void> biometricSignIn() async {
    final auth = context.read<AuthCubit>();
    final ok =
        await auth.biometricSignIn(widget.isPatient ? 'patient' : 'doctor');
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pushNamedAndRemoveUntil(
          widget.isPatient ? '/patient/home' : '/doctor/home', (_) => false);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(auth.biometricError)));
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ScreenStateCubit, ScreenUiState>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) {
    final roleName = isPatient ? 'Patient' : 'Doctor';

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: InkWell(
                        onTap: () => Navigator.pop(context),
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back, size: 15),
                        ),
                      ),
                    ),
                    const Text(
                      'Sign in',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: CarePalette.blueTint,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Signing in as $roleName · ',
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: CarePalette.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              GestureDetector(
                                onTap: toggleRole,
                                child: const Text(
                                  'Change',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: CarePalette.navy,
                                    fontWeight: FontWeight.w700,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Welcome back',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: CarePalette.navy,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Sign in to your ${roleName.toLowerCase()} account',
                          style: const TextStyle(
                              fontSize: 11, color: CarePalette.muted),
                        ),
                        const SizedBox(height: 18),
                        const Text('Email',
                            style: TextStyle(
                                fontSize: 10, color: CarePalette.muted)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: emailController,
                          autofocus: false,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          cursorColor: CarePalette.teal,
                          style: const TextStyle(fontSize: 12),
                          decoration: InputDecoration(
                            hintText: 'nadeen@email.com',
                            filled: true,
                            fillColor: Colors.white,
                            hintStyle: const TextStyle(
                              fontSize: 12,
                              color: CarePalette.muted,
                            ),
                            prefixIcon: const Icon(
                              Icons.mail_outline,
                              size: 15,
                              color: CarePalette.muted,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: CarePalette.line,
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: CarePalette.teal,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text('Password',
                            style: TextStyle(
                                fontSize: 10, color: CarePalette.muted)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: passwordController,
                          autofocus: false,
                          obscureText: obscurePassword,
                          textInputAction: TextInputAction.done,
                          cursorColor: CarePalette.teal,
                          style: const TextStyle(fontSize: 12),
                          decoration: InputDecoration(
                            hintText: '••••••••',
                            filled: true,
                            fillColor: Colors.white,
                            hintStyle: const TextStyle(
                              fontSize: 12,
                              color: CarePalette.muted,
                            ),
                            prefixIcon: const Icon(
                              Icons.lock_outline,
                              size: 15,
                              color: CarePalette.muted,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                  obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 15,
                                  color: CarePalette.muted),
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: showError
                                    ? const Color(0xFFD62839)
                                    : CarePalette.line,
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: CarePalette.teal,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                        if (showError) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Wrong email or password. $attemptsLeft attempts left.',
                            style: const TextStyle(
                                fontSize: 10, color: Color(0xFFD62839)),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ForgotPasswordScreen()),
                            ),
                            child: const Text(
                              'Forgot password?',
                              style: TextStyle(
                                  fontSize: 10, color: CarePalette.navy),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: signIn,
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            height: 46,
                            padding: const EdgeInsets.only(left: 22, right: 8),
                            decoration: BoxDecoration(
                              color: CarePalette.navy,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Sign in',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_forward,
                                    size: 15,
                                    color: CarePalette.navy,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        ...[
                          const Center(
                            child: Text(
                              'or unlock with',
                              style: TextStyle(
                                  fontSize: 10, color: CarePalette.muted),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [Icons.fingerprint, Icons.face]
                                .map(
                                  (icon) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6),
                                    child: InkWell(
                                      onTap: biometricSignIn,
                                      customBorder: const CircleBorder(),
                                      child: Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withOpacity(0.05),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Icon(icon,
                                            size: 22, color: CarePalette.navy),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => widget.isPatient
                              ? const CreateAccountScreen()
                              : const DoctorRegistrationScreen(startStep: 1)),
                    ),
                    child: const Text.rich(
                      TextSpan(
                        style:
                            TextStyle(fontSize: 10, color: CarePalette.muted),
                        children: [
                          TextSpan(text: "Don't have an account? "),
                          TextSpan(
                            text: 'Create one',
                            style: TextStyle(
                              color: CarePalette.navy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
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
