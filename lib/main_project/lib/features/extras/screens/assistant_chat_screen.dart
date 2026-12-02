import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/assistant_chat_cubit.dart';
import '../core/call_helper.dart';
import '../widgets/widgets.dart';

class AssistantChatScreen extends StatefulWidget {
  final String? initialQuestion;
  const AssistantChatScreen({super.key, this.initialQuestion});

  @override
  State<AssistantChatScreen> createState() => _AssistantChatScreenState();
}

class _AssistantChatScreenState extends State<AssistantChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final initial = widget.initialQuestion;
    if (initial != null && initial.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.read<AssistantChatCubit>().send(initial);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AssistantChatCubit, AssistantChatState>(
      listener: (_, __) => _scrollToEnd(),
      builder: (context, state) => GradientScaffold(
        title: 'Allergy Assistant',
        trailing: AssistantMenu(
            onClear: () => context.read<AssistantChatCubit>().clear()),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 6, 16, 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3D4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Demo assistant: sample rule-based replies only. Not a medical diagnosis or a live AI service.',
                style: TextStyle(fontSize: 11, color: Color(0xFF66511F)),
              ),
            ),
            Expanded(
              child: state.messages.isEmpty
                  ? AssistantWelcome(
                      onSuggestionTap: context.read<AssistantChatCubit>().send)
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      itemCount:
                          state.messages.length + (state.pending > 0 ? 1 : 0),
                      itemBuilder: (context, i) {
                        if (i == state.messages.length) {
                          return const AssistantBubble(
                            child: Text('Thinking…',
                                style: TextStyle(
                                    fontSize: 13, color: Colors.black54)),
                          );
                        }
                        final message = state.messages[i];
                        if (message.isUser) return UserBubble(message.text);
                        return ReplyView(
                          message: message,
                          onRetry: () =>
                              context.read<AssistantChatCubit>().retry(message),
                          onSuggest: context.read<AssistantChatCubit>().send,
                          onFeedback: (useful) {
                            context
                                .read<AssistantChatCubit>()
                                .feedback(message, useful);
                            showInfo(context, 'Thanks for your feedback');
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ChatInputBar(
                controller: _controller,
                onSend: context.read<AssistantChatCubit>().send),
          ],
        ),
      ),
    );
  }
}
