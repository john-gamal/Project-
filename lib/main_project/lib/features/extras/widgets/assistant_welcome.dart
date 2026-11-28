import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'white_card.dart';

/// Empty-chat state ("Hi, how can I help?" + suggestions).
class AssistantWelcome extends StatelessWidget {
  final ValueChanged<String> onSuggestionTap;
  const AssistantWelcome({super.key, required this.onSuggestionTap});

  Widget _suggestion(IconData icon, Color bg, Color fg, String text) {
    return InkWell(
      onTap: () => onSuggestionTap(text),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: 18, color: fg),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Text(text,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600))),
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      children: [
        WhiteCard(
          color: AppColors.purpleSoft,
          padding: const EdgeInsets.all(20),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white,
                child: Icon(Icons.auto_awesome, color: AppColors.purple),
              ),
              SizedBox(height: 14),
              Text('Hi, how can I help?',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              SizedBox(height: 6),
              Text(
                'Ask about allergies, reactions and medicines. '
                'I give general information, not a diagnosis.',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('Try asking',
            style: TextStyle(fontSize: 13, color: AppColors.muted)),
        const SizedBox(height: 8),
        WhiteCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            children: [
              _suggestion(Icons.water_drop_outlined, AppColors.redSoft,
                  AppColors.red, 'What are signs of a food allergy?'),
              const Divider(height: 1),
              _suggestion(Icons.medication_outlined, AppColors.blueSoft,
                  AppColors.blueText, 'Can I take ibuprofen with asthma?'),
              const Divider(height: 1),
              _suggestion(Icons.menu_book_outlined, AppColors.amberSoft,
                  AppColors.amberText, 'Explain cross-reactivity'),
            ],
          ),
        ),
      ],
    );
  }
}
