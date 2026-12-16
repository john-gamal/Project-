import 'core/care_palette.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/launch_cubit.dart';
import 'features/doctor/doctor_access_screen.dart';
import 'features/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'features/consultation_flow/theme.dart' show AppTheme;
import 'core/app_routes.dart';
import 'data/auth_service.dart';
import 'data/auth_cubit.dart';
import 'data/medical_store.dart';
import 'features/consultation_flow/bloc/consultation_cubit.dart';
import 'features/patient/patient_screens.dart';
import 'features/extras/core/emergency_card_store.dart';
import 'features/extras/bloc/assistant_chat_cubit.dart';
import 'screens/welcome_screen.dart';
import 'screens/quick_unlock_screen.dart';
import 'core/patient_bottom_navigation.dart';
import 'features/consultation_flow/bloc/call_media_cubit.dart';
import 'firebase_options.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'package:flutter/foundation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FirebaseAppCheck.instance.activate(
    providerWeb: kIsWeb ? WebDebugProvider() : null,
    providerAndroid: kReleaseMode
        ? const AndroidPlayIntegrityProvider()
        : const AndroidDebugProvider(),
  );

  runApp(MultiBlocProvider(providers: [
    BlocProvider<AuthCubit>(create: (_) => AuthCubit(AuthService.instance)),
    BlocProvider<MedicalStore>.value(value: MedicalStore.instance),
    BlocProvider<ConsultationCubit>(create: (_) => ConsultationCubit()),
    BlocProvider<CallMediaCubit>.value(value: CallMediaCubit.instance),
    BlocProvider<EmergencyCardStore>.value(value: EmergencyCardStore.instance),
    BlocProvider<AssistantChatCubit>.value(value: AssistantChatCubit.instance),
  ], child: const CareVaultApp()));
}

class CareVaultApp extends StatelessWidget {
  const CareVaultApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
      title: 'CareVault',
      debugShowCheckedModeBanner: false,
      theme:
          AppTheme.light.copyWith(scaffoldBackgroundColor: CarePalette.canvas),
      home: const LaunchGate(),
      onGenerateRoute: AppRoutes.generate);
}

class LaunchGate extends StatelessWidget {
  const LaunchGate({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<LaunchCubit>(
        create: (context) =>
            LaunchCubit(context.read<AuthCubit>())..initialize(),
        child: BlocBuilder<LaunchCubit, LaunchDestination>(
          builder: (context, destination) {
            switch (destination) {
              case LaunchDestination.loading:
                return const SplashScreen();
              case LaunchDestination.welcome:
                return const WelcomeScreen();
              case LaunchDestination.quickUnlock:
                return const QuickUnlockScreen();
              case LaunchDestination.doctorWaiting:
                return const DoctorAccessScreen();
              case LaunchDestination.doctor:
                return AppRoutes.doctorDashboard();
              case LaunchDestination.patient:
                return const PatientNavigationFrame(
                  route: '/patient/home',
                  child: PatientHomeScreen(),
                );
            }
          },
        ),
      );
}
