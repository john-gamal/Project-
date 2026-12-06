import '../core/care_palette.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/countdown_cubit.dart';
import 'package:flutter/material.dart';

class CheckEmailScreen extends StatefulWidget {
  final String email;
  const CheckEmailScreen({super.key, this.email = 'nadeen@email.com'});

  @override
  State<CheckEmailScreen> createState() => _CheckEmailScreenState();
}

class _CheckEmailScreenState extends State<CheckEmailScreen> {
  final _ui = CountdownCubit();
  int get secondsLeft => _ui.state;

  @override
  void dispose() {
    _ui.close();
    super.dispose();
  }

  void resend() => _ui.restart();

  @override
  Widget build(BuildContext context) => BlocBuilder<CountdownCubit, int>(
        bloc: _ui,
        builder: (context, _) => _buildPage(context),
      );

  Widget _buildPage(BuildContext context) {
    final counting = secondsLeft > 0;
    final time = '0:${secondsLeft.toString().padLeft(2, '0')}';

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
                      'Reset link sent',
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
                                color: Color(0xFFD9F2E6),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.mail_outline,
                                size: 32,
                                color: Color(0xFF22A06B),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Check your email',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w500,
                              color: CarePalette.navy,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'We sent a password reset link to ${widget.email}.\nIt expires in 30 minutes.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 11,
                                color: CarePalette.muted,
                                height: 1.4),
                          ),
                          const SizedBox(height: 14),
                          InkWell(
                            onTap: () {},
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
                                      'Open email app',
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
                          const SizedBox(height: 10),
                          InkWell(
                            onTap: counting ? null : resend,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                counting ? 'Resend in $time' : 'Resend link',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                  color: counting
                                      ? CarePalette.muted
                                      : CarePalette.navy,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            "Can't find it? Check your Spam folder.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 10, color: CarePalette.muted),
                          ),
                          const SizedBox(height: 6),
                          Center(
                            child: GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: const Text(
                                'Change email',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: CarePalette.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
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
