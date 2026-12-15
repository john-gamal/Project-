import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/medical_store.dart';
import '../data/doctor_workspace.dart';
import '../features/doctor/doctor_patients_screen.dart';
import '../features/patient/patient_screens.dart';
import '../features/documents/document_screens.dart';
import '../screens/welcome_screen.dart';
import '../features/consultation_flow/screens/consultation/audio_call_screen.dart';
import '../features/consultation_flow/screens/consultation/book_visit_screen.dart';
import '../features/consultation_flow/screens/consultation/booking_confirmed_screen.dart';
import '../features/consultation_flow/screens/consultation/choose_doctor_screen.dart';
import '../features/consultation_flow/screens/consultation/connection_lost_screen.dart';
import '../features/consultation_flow/screens/consultation/doctor_profile_screen.dart';
import '../features/consultation_flow/screens/consultation/secure_room_screen.dart';
import '../features/consultation_flow/screens/consultation/video_call_screen.dart';
import '../features/consultation_flow/screens/consultation/visit_details_screen.dart';
import '../features/consultation_flow/screens/consultation/visit_ended_screen.dart';
import '../features/consultation_flow/screens/consultation/visit_report_screen.dart';
import '../features/consultation_flow/screens/consultation/waiting_room_screen.dart';
import '../features/consultation_flow/screens/doctor/doctor_home_screen.dart';
import '../features/consultation_flow/screens/doctor/follow_up_confirmed_screen.dart';
import '../features/consultation_flow/screens/doctor/follow_up_screen.dart';
import '../features/consultation_flow/screens/doctor/new_prescription_screen.dart';
import '../features/consultation_flow/screens/doctor/patient_file_screen.dart';
import '../features/consultation_flow/screens/doctor/review_sign_screen.dart';
import '../features/consultation_flow/screens/doctor/saved_record_screen.dart';
import '../features/consultation_flow/screens/doctor/visit_summary_screen.dart';
import '../features/consultation_flow/bloc/new_prescription_cubit.dart';
import '../features/consultation_flow/bloc/book_visit_cubit.dart';
import '../features/consultation_flow/bloc/follow_up_cubit.dart';
import '../features/consultation_flow/bloc/review_sign_cubit.dart';
import '../features/consultation_flow/bloc/choose_doctor_cubit.dart';
import '../features/consultation_flow/bloc/audio_call_cubit.dart';
import '../features/consultation_flow/bloc/visit_ended_cubit.dart';
import '../features/consultation_flow/bloc/waiting_room_cubit.dart';
import '../data/auth_service.dart';
import '../features/consultation_flow/bloc/consultation_cubit.dart';
import '../features/consultation_flow/theme.dart';
import '../features/doctor/doctor_home_screen.dart' as legacy;
import '../features/extras/extras_routes.dart';
import 'patient_bottom_navigation.dart';
import '../features/patient/medical_id_screen.dart';
import '../features/doctor/doctor_access_screen.dart';
import '../features/doctor/doctor_profile_screen.dart';
import '../features/doctor/doctor_schedule_screen.dart';
import 'doctor_bottom_navigation.dart';

class AppRoutes {
  static const index = '/patient/home';
  static const assistant = ExtrasRoutes.assistant;
  static const emergencyCard = ExtrasRoutes.emergencyCard;

  static const chooseDoctor = '/consultation/choose-doctor';
  static const doctorProfile = '/consultation/doctor-profile';
  static const bookVisit = '/consultation/book-visit';
  static const bookingConfirmed = '/consultation/booking-confirmed';
  static const visitDetails = '/consultation/visit-details';
  static const secureRoom = '/consultation/secure-room';
  static const waitingRoom = '/consultation/waiting-room';
  static const videoCall = '/consultation/video-call';
  static const audioCall = '/consultation/audio-call';
  static const connectionLost = '/consultation/connection-lost';
  static const connectionFailed = '/consultation/connection-failed';
  static const visitEnded = '/consultation/visit-ended';
  static const visitReport = '/consultation/visit-report';

  static const doctorHome = '/doctor/home';
  static const doctorPending = '/doctor/access-pending';
  static const doctorAccount = '/doctor/profile';
  static const doctorSchedule = '/doctor/schedule';
  static const doctorPatients = '/doctor/patients';
  static const patientFile = '/doctor/patient-file';
  static const videoCallDoctor = '/doctor/video-call';
  static const visitSummary = '/doctor/visit-summary';
  static const newPrescription = '/doctor/new-prescription';
  static const reviewSign = '/doctor/review-sign';
  static const savedRecord = '/doctor/saved-record';
  static const followUp = '/doctor/follow-up';
  static const followUpConfirmed = '/doctor/follow-up-confirmed';

  static Route<dynamic> generate(RouteSettings settings) {
    final role = AuthService.instance.role;
    final name = settings.name ?? '';
    if ((name.startsWith('/doctor/') && role != 'doctor') ||
        ((name.startsWith('/patient/') ||
                name.startsWith('/consultation/') ||
                name.startsWith('/documents') ||
                name.startsWith('/extras/')) &&
            role != 'patient')) {
      return MaterialPageRoute(
          settings: settings, builder: (_) => const WelcomeScreen());
    }
    if (role == 'doctor' &&
        name.startsWith('/doctor/') &&
        name != doctorPending &&
        !AuthService.instance.doctorDemoReady) {
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => const DoctorAccessScreen(),
      );
    }
    final arg = settings.arguments;
    final doc = arg is MedicalDocument ? arg : null;
    final widget = switch (settings.name) {
      '/' => const WelcomeScreen(),
      '/patient/home' => const PatientHomeScreen(),
      '/patient/records' => const RecordHubScreen(),
      '/patient/history' => MedicalHistoryScreen(),
      '/patient/allergies' => AllergiesScreen(),
      '/patient/allergies/add' => const AddAllergyScreen(),
      '/patient/medications' => const MedicationsScreen(),
      '/patient/labs' => const LabsScreen(),
      '/patient/visits' => const VisitsScreen(),
      '/patient/visits/book' => _newScreen(AppRoutes.chooseDoctor)!,
      '/patient/notifications' => const NotificationsScreen(),
      '/patient/profile' => const ProfileScreen(),
      '/patient/medical-id' => const MedicalIdScreen(),
      '/patient/profile/edit' => const EditProfileScreen(),
      '/patient/logout' => const LogoutScreen(),
      '/doctor/home' => _newScreen(AppRoutes.doctorHome)!,
      doctorPending => const DoctorAccessScreen(),
      doctorAccount => const DoctorAccountScreen(),
      doctorSchedule => const DoctorScheduleScreen(),
      doctorPatients => const DoctorPatientsScreen(),
      '/doctor/legacy-home' => const legacy.DoctorHomeScreen(),
      '/documents' => const DocumentsScreen(),
      '/documents/upload' => const UploadDocumentScreen(),
      '/documents/progress' => UploadProgressScreen(
          name:
              arg is Map ? (arg['name']?.toString() ?? 'Document') : 'Document',
          kind: arg is Map
              ? (arg['kind']?.toString() ?? 'Document')
              : 'Document'),
      '/documents/image' => ImageViewerScreen(document: doc),
      '/documents/pdf' => PdfViewerScreen(document: doc),
      '/documents/ocr' => OcrScreen(document: doc),
      '/documents/share' => ShareDoctorScreen(document: doc),
      '/documents/access' => const ShareDoctorScreen(),
      '/documents/restricted' => const RestrictedAccessScreen(),
      _ => ExtrasRoutes.build(settings.name) ??
          _newScreen(settings.name) ??
          const UnknownRouteScreen(),
    };
    final isPatientPage = name.startsWith('/patient/') ||
        name.startsWith('/consultation/') ||
        name.startsWith('/documents') ||
        name.startsWith('/extras/');

    final isCall =
        name == audioCall || name == videoCall || name == '/doctor/audio-call';
    final isDoctorTabPage = name == doctorHome ||
        name == doctorPatients ||
        name == doctorSchedule ||
        name == doctorAccount;
    return MaterialPageRoute(
      builder: (_) {
        if (isPatientPage && !isCall) {
          return PatientNavigationFrame(
            route: name,
            child: widget,
          );
        }

        if (isDoctorTabPage) {
          return DoctorNavigationFrame(
            route: name,
            child: widget,
          );
        }

        return widget;
      },
      settings: settings,
    );
  }

  static Widget doctorDashboard() => DoctorNavigationFrame(
        route: doctorHome,
        child: _newScreen(doctorHome)!,
      );
  static Widget? _newScreen(String? name) {
    final screen = switch (name) {
      chooseDoctor => BlocProvider(
          create: (_) => ChooseDoctorCubit(),
          child: const ChooseDoctorScreen()),
      doctorProfile => const DoctorProfileScreen(),
      bookVisit => BlocProvider(
          create: (context) => BookVisitCubit(
              initialTime: context.read<ConsultationCubit>().state.time),
          child: const BookVisitScreen()),
      bookingConfirmed => const BookingConfirmedScreen(),
      visitDetails => const VisitDetailsScreen(),
      secureRoom => const SecureRoomScreen(),
      waitingRoom => BlocProvider(
          create: (_) => WaitingRoomCubit(), child: const WaitingRoomScreen()),
      videoCall => const VideoCallScreen(),
      '/doctor/audio-call' => BlocProvider(
          create: (_) => AudioCallCubit(),
          child: const AudioCallScreen(isDoctor: true)),
      audioCall => BlocProvider(
          create: (_) => AudioCallCubit(), child: const AudioCallScreen()),
      connectionLost => const ConnectionLostScreen(),
      connectionFailed => const ConnectionLostScreen(failed: true),
      visitEnded => BlocProvider(
          create: (_) => VisitEndedCubit(), child: const VisitEndedScreen()),
      visitReport => const VisitReportScreen(),
      doctorHome => const DoctorHomeScreen(),
      patientFile => const PatientFileScreen(),
      videoCallDoctor => VideoCallScreen(
          isDoctor: true,
          remoteName: DoctorWorkspace.selected?.name ?? 'Patient',
          remoteInitials: DoctorWorkspace.selected?.initials ?? '?'),
      visitSummary => const VisitSummaryScreen(),
      newPrescription => BlocProvider(
          create: (_) => NewPrescriptionCubit(),
          child: const NewPrescriptionScreen()),
      reviewSign => BlocProvider(
          create: (_) => ReviewSignCubit(), child: const ReviewSignScreen()),
      savedRecord => const SavedRecordScreen(),
      followUp => BlocProvider(
          create: (_) => FollowUpCubit(), child: const FollowUpScreen()),
      followUpConfirmed => const FollowUpConfirmedScreen(),
      _ => null,
    };
    return screen == null ? null : Theme(data: AppTheme.light, child: screen);
  }
}

class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: const Center(child: Text('This route is not available.')));
}
