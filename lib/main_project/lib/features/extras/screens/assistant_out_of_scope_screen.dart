import 'package:flutter/material.dart';
import 'assistant_chat_screen.dart';

/// Chat opened on the Out of scope state.
class AssistantOutOfScopeScreen extends StatelessWidget {
  const AssistantOutOfScopeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AssistantChatScreen(initialQuestion: 'Which phone should I buy this month?');
  }
}
