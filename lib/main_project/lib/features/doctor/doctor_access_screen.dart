import '../../core/care_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/app_routes.dart';
import '../../data/auth_cubit.dart';
import '../../data/auth_service.dart';
import 'bloc/doctor_access_cubit.dart';

class DoctorAccessScreen extends StatelessWidget {
  const DoctorAccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DoctorAccessCubit>(
      create: (_) => DoctorAccessCubit(AuthService.instance)..start(),
      child: const _DoctorAccessView(),
    );
  }
}

class _DoctorAccessView extends StatelessWidget {
  const _DoctorAccessView();

  void _enter(BuildContext context) {
    if (!context.read<DoctorAccessCubit>().state.canEnterDemoWorkspace) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.doctorHome,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    const navy = CarePalette.navy;
    return BlocListener<DoctorAccessCubit, DoctorAccessState>(
      listenWhen: (a, b) => !a.canEnterDemoWorkspace && b.canEnterDemoWorkspace,
      listener: (context, state) {
        if (context.mounted) _enter(context);
      },
      child: Scaffold(
        backgroundColor: CarePalette.wash,
        appBar: AppBar(
          title: const Text('Doctor account setup'),
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: false,
          actions: [
            TextButton(
              onPressed: () async {
                await context.read<AuthCubit>().signOut();
                if (context.mounted) {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/', (_) => false);
                }
              },
              child: const Text('Log out'),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: BlocBuilder<DoctorAccessCubit, DoctorAccessState>(
                builder: (context, state) {
                  final ready = state.canEnterDemoWorkspace;
                  return Card(
                    color: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22)),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(
                              ready
                                  ? Icons.check_circle_outline
                                  : Icons.hourglass_top_rounded,
                              color: CarePalette.teal,
                              size: 58),
                          const SizedBox(height: 16),
                          Text(
                              ready
                                  ? 'Demo workspace ready'
                                  : 'Setting up your account',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: navy)),
                          const SizedBox(height: 8),
                          Text(
                              'Doctor: ${AuthService.instance.name ?? 'Doctor'}',
                              textAlign: TextAlign.center),
                          if (AuthService.instance.doctorProofName != null) ...[
                            const SizedBox(height: 8),
                            Text(
                                'Submitted document: ${AuthService.instance.doctorProofName}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.black54)),
                          ],
                          const SizedBox(height: 20),
                          Text(
                              ready
                                  ? '00:00'
                                  : '00:${state.secondsRemaining.toString().padLeft(2, '0')}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: navy)),
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: ready
                                ? 1
                                : (60 - state.secondsRemaining).clamp(0, 60) /
                                    60,
                            minHeight: 7,
                            borderRadius: BorderRadius.circular(6),
                            backgroundColor: CarePalette.mint,
                            color: CarePalette.teal,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Your certificate was saved locally for this prototype. '
                            'After the 60-second setup period, you can enter the demo doctor workspace. '
                            'This does NOT verify your professional license or approve you to treat patients. '
                            'Real verification requires a secure backend and an authorized reviewer.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 13,
                                height: 1.45,
                                color: Colors.black87),
                          ),
                          const SizedBox(height: 22),
                          FilledButton(
                            onPressed: ready ? () => _enter(context) : null,
                            style: FilledButton.styleFrom(
                                backgroundColor: navy,
                                minimumSize: const Size.fromHeight(50)),
                            child: Text(ready
                                ? 'Enter doctor workspace'
                                : 'Please wait...'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
