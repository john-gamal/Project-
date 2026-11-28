import 'package:flutter/material.dart';
import 'assistant_home_screen.dart';
import 'assistant_answer_screen.dart';
import 'assistant_out_of_scope_screen.dart';
import 'assistant_emergency_screen.dart';
import 'assistant_low_confidence_screen.dart';
import 'emergency_card_screen.dart';
import 'edit_emergency_card_screen.dart';
import 'lock_screen_access.dart';

class ExtrasGallery extends StatelessWidget {
  const ExtrasGallery({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <String, WidgetBuilder>{
      '1 · Assistant home': (_) => const AssistantHomeScreen(),
      '2 · Answer · Warnings': (_) => const AssistantAnswerScreen(),
      '3 · Out of scope': (_) => const AssistantOutOfScopeScreen(),
      '4 · Emergency indicators': (_) => const AssistantEmergencyScreen(),
      '5 · Low confidence': (_) => const AssistantLowConfidenceScreen(),
      '6 · Emergency card': (_) => const EmergencyCardScreen(),
      '7 · Edit card': (_) => const EditEmergencyCardScreen(),
      '8 · Lock screen access': (_) => const LockScreenAccess(),
    };
    return Scaffold(
      appBar: AppBar(title: const Text('MediCore · Extras')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: items.entries
            .map((e) => Card(
                  child: ListTile(
                    minTileHeight: 56,
                    title: Text(e.key),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                        context, MaterialPageRoute(builder: e.value)),
                  ),
                ))
            .toList(),
      ),
    );
  }
}
