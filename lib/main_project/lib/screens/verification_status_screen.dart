import '../core/care_palette.dart';
import 'package:flutter/material.dart';
import 'doctor_registration_screen.dart';
import 'welcome_screen.dart';

class VerificationStatusScreen extends StatelessWidget {
  final bool rejected;
  final String rejectionReason;

  const VerificationStatusScreen({
    super.key,
    this.rejected = false,
    this.rejectionReason =
        'The license image is unclear. Please upload a clear photo or PDF.',
  });

  @override
  Widget build(BuildContext context) {
    const grey = CarePalette.muted;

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
                const SizedBox(height: 18),
                const Text(
                  'Verification',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              color: rejected
                                  ? const Color(0xFFFDE2E4)
                                  : const Color(0xFFFFF1D6),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              rejected
                                  ? Icons.error_outline
                                  : Icons.access_time,
                              size: 32,
                              color: rejected
                                  ? const Color(0xFFD62839)
                                  : const Color(0xFFF59E0B),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          rejected
                              ? 'Verification needs attention'
                              : 'Verification in progress',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: CarePalette.navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          rejected
                              ? "We couldn't approve your documents. Please fix the issue below and submit them again."
                              : 'We are reviewing your license and credentials. You will be notified once your account is active.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 10.5, color: grey, height: 1.5),
                        ),
                        const SizedBox(height: 16),
                        if (rejected) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDECEE),
                              borderRadius: BorderRadius.circular(14),
                              border:
                                  Border.all(color: const Color(0xFFF5B5BB)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Reason',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFD62839),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  rejectionReason,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: CarePalette.ink,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFD9F2E6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check,
                                        size: 15, color: Color(0xFF16A34A)),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Application submitted',
                                          style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Today, 10:42 AM',
                                          style: TextStyle(
                                              fontSize: 9, color: grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: rejected
                                          ? const Color(0xFFFDE2E4)
                                          : const Color(0xFFFFF1D6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      rejected
                                          ? Icons.close
                                          : Icons.access_time,
                                      size: 15,
                                      color: rejected
                                          ? const Color(0xFFD62839)
                                          : const Color(0xFFF59E0B),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          rejected
                                              ? 'Documents rejected'
                                              : 'Documents under review',
                                          style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          rejected
                                              ? 'Please upload them again'
                                              : 'Usually 24 to 48 hours',
                                          style: const TextStyle(
                                              fontSize: 9, color: grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: rejected
                                          ? const Color(0xFFFDE2E4)
                                          : const Color(0xFFFFF1D6),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      rejected ? 'Rejected' : 'Pending',
                                      style: TextStyle(
                                        fontSize: 8,
                                        fontWeight: FontWeight.w700,
                                        color: rejected
                                            ? const Color(0xFFD62839)
                                            : const Color(0xFFD97706),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: const BoxDecoration(
                                      color: CarePalette.wash,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.shield_outlined,
                                        size: 15, color: grey),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Account activation',
                                          style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          rejected
                                              ? 'On hold'
                                              : 'After approval',
                                          style: const TextStyle(
                                              fontSize: 9, color: grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const DoctorRegistrationScreen(startStep: 1),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: rejected ? CarePalette.navy : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Edit documents',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color:
                            rejected ? Colors.white : CarePalette.navy,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'Contact support',
                      style:
                          TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                      (route) => false,
                    );
                  },
                  child: const Text(
                    'Log out',
                    style: TextStyle(
                      fontSize: 10,
                      color: Color(0xFFD62839),
                      fontWeight: FontWeight.w600,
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
