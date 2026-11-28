import 'package:flutter/material.dart';
import '../core/app_colors.dart';

class UserBubble extends StatelessWidget {
  final String text;
  const UserBubble(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 260),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
            color: AppColors.ink, borderRadius: BorderRadius.circular(20)),
        child: Text(text,
            style: const TextStyle(color: Colors.white, fontSize: 14)),
      ),
    );
  }
}

class AssistantBubble extends StatelessWidget {
  final Widget child;
  final Color color;
  const AssistantBubble(
      {super.key, required this.child, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          margin: const EdgeInsets.only(right: 8, top: 4),
          decoration: const BoxDecoration(
              color: AppColors.purpleSoft, shape: BoxShape.circle),
          child: const Icon(Icons.auto_awesome,
              size: 14, color: AppColors.purple),
        ),
        Flexible(
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(20)),
            child: child,
          ),
        ),
      ],
    );
  }
}

class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSend;
  const ChatInputBar(
      {super.key, required this.controller, required this.onSend});

  void _submit() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    controller.clear();
    onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 4, 6, 4),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(30)),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  hintText: 'Ask about allergies or medications',
                  hintStyle: TextStyle(fontSize: 13, color: AppColors.muted),
                  border: InputBorder.none,
                ),
              ),
            ),
            InkWell(
              customBorder: const CircleBorder(),
              onTap: _submit,
              child: Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                    color: AppColors.ink, shape: BoxShape.circle),
                child: const Icon(Icons.send, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three-dot menu with "Clear chat".
class AssistantMenu extends StatelessWidget {
  final VoidCallback onClear;
  const AssistantMenu({super.key, required this.onClear});

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear chat?'),
        content: const Text('This removes the conversation from this device.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Clear',
                  style: TextStyle(color: AppColors.red))),
        ],
      ),
    );
    if (ok == true) onClear();
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'More',
      icon: Container(
        width: 44,
        height: 44,
        decoration:
            const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        child: const Icon(Icons.more_horiz, size: 20, color: AppColors.ink),
      ),
      onSelected: (v) {
        if (v == 'clear') _confirmClear(context);
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'clear', child: Text('Clear chat')),
      ],
    );
  }
}
