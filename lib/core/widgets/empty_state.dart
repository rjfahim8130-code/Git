import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class EmptyState extends StatelessWidget {
  final IconData icon; final String title; final String? subtitle; final Widget? action;
  const EmptyState({super.key, required this.icon, required this.title, this.subtitle, this.action});
  @override
  Widget build(BuildContext context) {
    return Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        Container(width: 90, height: 90,
          decoration: BoxDecoration(color: AppColors.cardDark, borderRadius: BorderRadius.circular(24)),
          child: Icon(icon, size: 48, color: AppColors.textSecondary)),
        const SizedBox(height: 20),
        Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(subtitle!, textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
        ],
        if (action != null) ...[const SizedBox(height: 20), action!],
      ],
    )));
  }
}
