import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/assistant_responder.dart';
import '../core/call_helper.dart';
import 'chat_widgets.dart';
import 'primary_button.dart';
import 'tag.dart';
import 'tap_chip.dart';

class DisclaimerBox extends StatelessWidget {
  final String text;
  const DisclaimerBox(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: AppColors.amberSoft, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 16, color: AppColors.amberText),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style:
                    const TextStyle(fontSize: 12, color: AppColors.amberText)),
          ),
        ],
      ),
    );
  }
}

class ReplyView extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onRetry;
  final ValueChanged<bool> onFeedback;
  final ValueChanged<String> onSuggest;

  const ReplyView({
    super.key,
    required this.message,
    required this.onRetry,
    required this.onFeedback,
    required this.onSuggest,
  });

  @override
  Widget build(BuildContext context) {
    switch (message.kind) {
      case ReplyKind.answer:
        return _answer(context);
      case ReplyKind.outOfScope:
        return _outOfScope();
      case ReplyKind.emergency:
        return _emergency(context);
      case ReplyKind.error:
        return _error();
      case ReplyKind.lowConfidence:
        return _lowConfidence();
    }
  }

  Widget _answer(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AssistantBubble(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message.text,
                  style: const TextStyle(fontSize: 14, height: 1.4)),
              if (message.recordNote != null) ...[
                const SizedBox(height: 10),
                Tag(message.recordNote!,
                    bg: AppColors.redSoft,
                    fg: AppColors.redDark,
                    icon: Icons.warning_amber_rounded),
              ],
              if (message.sources.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Example references (not live)',
                    style: TextStyle(fontSize: 12, color: AppColors.muted)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: message.sources
                      .map((s) => TapChip(s,
                          bg: AppColors.blueSoft,
                          fg: AppColors.blueText,
                          onTap: () => showInfo(context,
                              'External reference not connected (demo)')))
                      .toList(),
                ),
              ],
              const SizedBox(height: 12),
              const DisclaimerBox(
                  'General information only. Not medical advice. Ask your doctor.'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 36, bottom: 12),
          child: Wrap(spacing: 8, children: [
            TapChip('Helpful',
                selected: message.helpful == true,
                onTap: () => onFeedback(true)),
            TapChip('Not helpful',
                selected: message.helpful == false,
                onTap: () => onFeedback(false)),
          ]),
        ),
      ],
    );
  }

  Widget _outOfScope() {
    return AssistantBubble(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message.text, style: const TextStyle(fontSize: 14, height: 1.4)),
          const SizedBox(height: 12),
          const Text('You could ask me',
              style: TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in const [
              'Allergy symptoms',
              'Medicine safety',
              'My allergies'
            ])
              TapChip(s,
                  bg: AppColors.purpleSoft,
                  fg: AppColors.purple,
                  onTap: () => onSuggest(s)),
          ]),
        ],
      ),
    );
  }

  Widget _emergency(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
              color: AppColors.red, borderRadius: BorderRadius.circular(22)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(children: [
                Icon(Icons.warning_amber_rounded, color: Colors.white),
                SizedBox(width: 8),
                Text('This may be an emergency',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 8),
              const Text(
                'Call emergency services now. If you have a prescribed '
                'epinephrine auto-injector, use it as directed and stay with someone.',
                style:
                    TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: 'Call emergency $emergencyNumber',
                icon: Icons.call,
                color: Colors.white,
                textColor: AppColors.redDark,
                onPressed: () => confirmCall(context, 'emergency services',
                    number: emergencyNumber),
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'Call my emergency contact',
                color: AppColors.redDark,
                onPressed: () => confirmCall(context, 'Ahmed Combs',
                    number: '+20 100 000 0000'),
              ),
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'Share location',
                icon: Icons.location_on_outlined,
                color: AppColors.redDark,
                onPressed: () => showInfo(
                    context, 'Location sharing needs a location plugin (demo)'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const DisclaimerBox(
            'I cannot diagnose. This guidance is general and does not replace emergency care.'),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _error() {
    return AssistantBubble(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.error_outline, size: 18, color: AppColors.amberText),
            SizedBox(width: 8),
            Flexible(
              child: Text("Couldn't generate an answer",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
            ),
          ]),
          const SizedBox(height: 4),
          const Text('Something went wrong. Please try again in a moment.',
              style: TextStyle(fontSize: 12, color: AppColors.muted)),
          if (!message.resolved) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Try again'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 44),
                foregroundColor: AppColors.ink,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _lowConfidence() {
    return AssistantBubble(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message.text, style: const TextStyle(fontSize: 14, height: 1.4)),
          const SizedBox(height: 10),
          const Wrap(spacing: 8, runSpacing: 8, children: [
            Tag('Low confidence',
                bg: AppColors.amberSoft,
                fg: AppColors.amberText,
                icon: Icons.signal_cellular_alt_1_bar),
            Tag('No source found',
                bg: AppColors.amberSoft,
                fg: AppColors.amberText,
                icon: Icons.link_off),
          ]),
        ],
      ),
    );
  }
}
