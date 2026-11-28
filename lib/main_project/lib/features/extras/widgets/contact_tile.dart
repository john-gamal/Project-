import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'white_card.dart';

class ContactTile extends StatelessWidget {
  final String name;
  final String relation;
  final String phone;
  final bool editable;
  final VoidCallback? onAction; // call (view mode) or edit (editable mode)
  const ContactTile({
    super.key,
    required this.name,
    required this.relation,
    required this.phone,
    this.editable = false,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.purpleSoft,
            child: Icon(Icons.person_outline, color: AppColors.purple),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700)),
                Text('$relation · $phone',
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
          InkWell(
            customBorder: const CircleBorder(),
            onTap: onAction,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: editable ? Colors.transparent : AppColors.green,
                  shape: BoxShape.circle),
              child: Icon(editable ? Icons.edit_outlined : Icons.call,
                  size: 18,
                  color: editable ? AppColors.muted : Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
