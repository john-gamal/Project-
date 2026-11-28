import 'package:flutter/material.dart';
import 'assistant_chat_screen.dart';

/// Chat opened on the Answer · Warnings state.
class AssistantAnswerScreen extends StatelessWidget {
  const AssistantAnswerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AssistantChatScreen(initialQuestion: 'Can someone allergic to penicillin take other antibiotics?');
  }
}
