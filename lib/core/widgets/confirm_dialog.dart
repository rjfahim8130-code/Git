import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ConfirmDialog {
  ConfirmDialog._();
  static Future<bool> show(BuildContext context, {
    required String title, required String message,
    String confirmLabel = 'Confirm', bool destructive = false,
  }) async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title), content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: destructive ? ElevatedButton.styleFrom(backgroundColor: AppColors.danger) : null,
            onPressed: () => Navigator.pop(ctx, true), child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return res ?? false;
  }
}
