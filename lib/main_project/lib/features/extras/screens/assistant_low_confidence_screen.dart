import 'package:flutter/material.dart';
import 'assistant_chat_screen.dart';

/// Chat opened on the error → Low confidence state (tap Try again).
class AssistantLowConfidenceScreen extends StatelessWidget {
  const AssistantLowConfidenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AssistantChatScreen(initialQuestion: 'Is it safe to mix these two supplements?');
  }
}
