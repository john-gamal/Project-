import 'package:flutter/material.dart';
import 'assistant_chat_screen.dart';

/// Chat opened on the Emergency indicators state.
class AssistantEmergencyScreen extends StatelessWidget {
  const AssistantEmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AssistantChatScreen(initialQuestion: "My throat feels tight and it's hard to breathe after eating");
  }
}
