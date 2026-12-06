import '../core/care_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/screen_state_cubit.dart';
import '../data/auth_cubit.dart'; // FIREBASE
import 'package:project/screens/chek_email_screen.dart';
import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  final _ui = ScreenStateCubit({'error': null});
  String? get error => _ui.read<String?>('error');

  @override
  void dispose() {
    emailController.dispose();
    _ui.close();
    super.dispose();
  }

  Future<void> sendResetLink() async {
    final email = emailController.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      _ui.set('error', 'Please enter a valid email.');
      return;
    }
    _ui.set('error', null);

    // FIREBASE: Firebase sends the reset email
    final failure = await context.read<AuthCubit>().sendPasswordReset(email);
    if (!mounted) return;
    if (failure != null) {
      _ui.set('error', failure);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CheckEmailScreen(email: email)),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ScreenStateCubit, ScreenUiState>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) {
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
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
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
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back, size: 16),
                        ),
                      ),
                    ),
                    const Text(
                      'Forgot password',
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                  ],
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
                              width: 78,
                              height: 78,
                              decoration: const BoxDecoration(
                                color: CarePalette.mint,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.lock_outline,
                                size: 32,
                                color: CarePalette.teal,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Reset your password',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w500,
                              color: CarePalette.navy,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Enter the email linked to your account and we'll send you a reset link.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 11,
                                color: CarePalette.muted,
                                height: 1.4),
                          ),
                          const SizedBox(height: 14),
                          const Text('Email',
                              style: TextStyle(
                                  fontSize: 10, color: CarePalette.muted)),
                          const SizedBox(height: 6),
                          Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: error != null
                                    ? const Color(0xFFD62839)
                                    : CarePalette.teal,
                                width: 1.2,
                              ),
                            ),
                            child: TextField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(fontSize: 12),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'nadeen@email.com',
                                hintStyle: TextStyle(
                                    fontSize: 12, color: CarePalette.muted),
                                prefixIcon: Icon(Icons.mail_outline,
                                    size: 16, color: CarePalette.muted),
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 13),
                              ),
                            ),
                          ),
                          if (error != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              error!,
                              style: const TextStyle(
                                  fontSize: 10, color: Color(0xFFD62839)),
                            ),
                          ],
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: sendResetLink,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              height: 48,
                              padding:
                                  const EdgeInsets.only(left: 22, right: 8),
                              decoration: BoxDecoration(
                                color: CarePalette.navy,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Send reset link',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 32,
                                    height: 32,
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
                        ],
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 10, color: CarePalette.muted),
                      children: [
                        TextSpan(text: 'Remember it? '),
                        TextSpan(
                          text: 'Back to sign in',
                          style: TextStyle(
                            color: CarePalette.navy,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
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
