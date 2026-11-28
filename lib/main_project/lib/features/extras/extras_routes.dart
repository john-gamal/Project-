import 'package:flutter/material.dart';
import 'screens/assistant_home_screen.dart';
import 'screens/assistant_answer_screen.dart';
import 'screens/assistant_out_of_scope_screen.dart';
import 'screens/assistant_emergency_screen.dart';
import 'screens/assistant_low_confidence_screen.dart';
import 'screens/emergency_card_screen.dart';
import 'screens/edit_emergency_card_screen.dart';
import 'screens/lock_screen_access.dart';
import 'screens/extras_gallery.dart';

class ExtrasRoutes {
  static const assistant = '/extras/assistant';
  static const exampleAnswer = '/extras/assistant/answer';
  static const exampleOutOfScope = '/extras/assistant/out-of-scope';
  static const exampleEmergency = '/extras/assistant/emergency';
  static const exampleLowConfidence = '/extras/assistant/low-confidence';
  static const emergencyCard = '/extras/emergency-card';
  static const editEmergencyCard = '/extras/emergency-card/edit';
  static const lockScreenPreview = '/extras/emergency-card/lock-preview';
  static const gallery = '/extras/gallery';

  static Widget? build(String? route) => switch (route) {
        assistant => const AssistantHomeScreen(),
        exampleAnswer => const AssistantAnswerScreen(),
        exampleOutOfScope => const AssistantOutOfScopeScreen(),
        exampleEmergency => const AssistantEmergencyScreen(),
        exampleLowConfidence => const AssistantLowConfidenceScreen(),
        emergencyCard => const EmergencyCardScreen(),
        editEmergencyCard => const EditEmergencyCardScreen(),
        lockScreenPreview => const LockScreenAccess(),
        gallery => const ExtrasGallery(),
        _ => null,
      };
}
