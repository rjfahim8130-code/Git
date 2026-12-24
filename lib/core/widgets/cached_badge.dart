import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CachedBadge extends StatelessWidget {
  const CachedBadge({super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: const Text('cached', style: TextStyle(
        fontSize: 10, color: AppColors.warning, fontWeight: FontWeight.w600)),
    );
  }
}
