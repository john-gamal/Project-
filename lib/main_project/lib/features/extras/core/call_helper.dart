import 'package:flutter/material.dart';
import 'app_colors.dart';

const emergencyNumber = '123';

void showInfo(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<void> confirmCall(BuildContext context, String label,
    {String? number}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Call $label?'),
      content: number == null ? null : Text(number),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Call', style: TextStyle(color: AppColors.red))),
      ],
    ),
  );
  if (ok == true && context.mounted) {
    showInfo(context, 'Calling $label… (demo)');
  }
}
