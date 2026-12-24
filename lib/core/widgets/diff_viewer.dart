import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class DiffViewer extends StatelessWidget {
  final String patch;
  const DiffViewer({super.key, required this.patch});
  @override
  Widget build(BuildContext context) {
    final lines = patch.split('\n');
    return Container(
      width: double.infinity, color: AppColors.surfaceDark,
      child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final line in lines)
          Container(width: 1000, color: _bg(line),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            child: Text(line, style: TextStyle(
              fontFamily: 'monospace', fontSize: 12, height: 1.4, color: _fg(line))))],
      )),
    );
  }
  Color _bg(String line) {
    if (line.startsWith('@@')) return AppColors.accent.withValues(alpha: 0.10);
    if (line.startsWith('+')) return AppColors.primary.withValues(alpha: 0.12);
    if (line.startsWith('-')) return AppColors.danger.withValues(alpha: 0.12);
    return Colors.transparent;
  }
  Color _fg(String line) {
    if (line.startsWith('@@')) return AppColors.accent;
    if (line.startsWith('+')) return AppColors.primary;
    if (line.startsWith('-')) return AppColors.danger;
    return AppColors.textPrimary;
  }
}
