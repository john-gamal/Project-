import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/ui.dart';
import 'core/app_routes.dart';
import 'data/auth_service.dart';
import 'data/auth_cubit.dart';
import 'data/medical_store.dart';
import 'features/consultation_flow/bloc/consultation_cubit.dart';
import 'features/patient/patient_screens.dart';
import 'screens/welcome_screen.dart';
import 'screens/quick_unlock_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MultiBlocProvider(providers: [
    BlocProvider<AuthCubit>(create: (_) => AuthCubit(AuthService.instance)),
    BlocProvider<MedicalStore>.value(value: MedicalStore.instance),
    BlocProvider<ConsultationCubit>(create: (_) => ConsultationCubit()),
  ], child: const MediCoreApp()));
}

class MediCoreApp extends StatelessWidget {
  const MediCoreApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
      title: 'MediCore',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF6F5FC),
          colorScheme: ColorScheme.fromSeed(seedColor: blue)),
      home: const LaunchGate(),
      onGenerateRoute: AppRoutes.generate);
}

class LaunchGate extends StatefulWidget {
  const LaunchGate({super.key});
  @override
  State<LaunchGate> createState() => _LaunchGateState();
}

class _LaunchGateState extends State<LaunchGate> {
  late final Future<bool> restored = context.read<AuthCubit>().restore();
  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
      future: restored,
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        if (snapshot.data != true) return const WelcomeScreen();
        return FutureBuilder<bool>(
            future: context.read<AuthCubit>().biometricEnabled,
            builder: (context, b) {
              if (!b.hasData)
                return const Scaffold(
                    body: Center(child: CircularProgressIndicator()));
              if (b.data == true) return const QuickUnlockScreen();
              return context.read<AuthCubit>().role == 'doctor'
                  ? AppRoutes.doctorDashboard()
                  : const PatientHomeScreen();
            });
      });
}
