import 'package:flutter/material.dart';
import '../core/assistant_responder.dart';
import '../core/call_helper.dart';
import '../widgets/widgets.dart';

/// The real chat. Shows the welcome state when empty, then the 4 reply
/// states (answer / out of scope / emergency / error → low confidence).
class AssistantChatScreen extends StatefulWidget {
  final String? initialQuestion;
  const AssistantChatScreen({super.key, this.initialQuestion});

  @override
  State<AssistantChatScreen> createState() => _AssistantChatScreenState();
}

class _AssistantChatScreenState extends State<AssistantChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<ChatMessage> _messages = [];
  int _pending = 0;
  int _generation = 0; // bumps on "Clear chat" so late replies are dropped

  @override
  void initState() {
    super.initState();
    final q = widget.initialQuestion;
    if (q != null) {
      _messages
        ..add(ChatMessage.user(q))
        ..add(AssistantResponder.reply(q));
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
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String question) async {
    final gen = _generation;
    setState(() {
      _messages.add(ChatMessage.user(question));
      _pending++;
    });
    _scrollToEnd();
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted || gen != _generation) return;
    setState(() {
      _pending--;
      _messages.add(AssistantResponder.reply(question));
    });
    _scrollToEnd();
  }

  void _retry(ChatMessage failed) {
    setState(() {
      failed.resolved = true;
      _messages.add(AssistantResponder.lowConfidenceReply());
    });
    _scrollToEnd();
  }

  void _clear() {
    setState(() {
      _generation++;
      _pending = 0;
      _messages.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: 'Allergy Assistant',
      trailing: AssistantMenu(onClear: _clear),
      body: _messages.isEmpty
          ? AssistantWelcome(onSuggestionTap: _send)
          : ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              itemCount: _messages.length + (_pending > 0 ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == _messages.length) {
                  return const AssistantBubble(
                    child: Text('Thinking…',
                        style: TextStyle(fontSize: 13, color: Colors.black54)),
                  );
                }
                final m = _messages[i];
                if (m.isUser) return UserBubble(m.text);
                return ReplyView(
                  message: m,
                  onRetry: () => _retry(m),
                  onSuggest: _send,
                  onFeedback: (v) {
                    setState(() => m.helpful = v);
                    showInfo(context, 'Thanks for your feedback');
                  },
                );
              },
            ),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ChatInputBar(controller: _controller, onSend: _send),
          AppBottomNav(
            current: AppTab.assistant,
            onTap: (tab) {
              // Wire these to your real navigation (Home / Records / ...).
              if (tab != AppTab.assistant) {
                showInfo(context, '${tab.label} is not part of this slide (demo)');
              }
            },
          ),
        ],
      ),
    );
  }
}
