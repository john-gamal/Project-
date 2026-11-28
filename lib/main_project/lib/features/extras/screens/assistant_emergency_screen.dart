import 'package:flutter/material.dart';
import 'assistant_chat_screen.dart';

class AssistantEmergencyScreen extends StatelessWidget {
  const AssistantEmergencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AssistantChatScreen(
        initialQuestion:
            "My throat feels tight and it's hard to breathe after eating");
  }
}
