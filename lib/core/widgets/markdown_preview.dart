import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../theme/app_colors.dart';

class MarkdownPreview extends StatelessWidget {
  final String data;
  const MarkdownPreview({super.key, required this.data});
  @override
  Widget build(BuildContext context) {
    return Markdown(
      data: data, padding: const EdgeInsets.all(16),
      styleSheet: MarkdownStyleSheet(
        p: const TextStyle(color: AppColors.textPrimary, height: 1.5),
        h1: const TextStyle(color: AppColors.textPrimary, fontSize: 22, fontWeight: FontWeight.bold),
        h2: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
        h3: const TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.bold),
        code: const TextStyle(fontFamily: 'monospace', backgroundColor: AppColors.cardDark, color: AppColors.accent),
        codeblockDecoration: BoxDecoration(color: AppColors.cardDark, borderRadius: BorderRadius.circular(8)),
        blockquoteDecoration: BoxDecoration(color: AppColors.cardDark, border: Border(left: BorderSide(color: AppColors.accent, width: 3))),
        listBullet: const TextStyle(color: AppColors.textPrimary),
      ),
    );
  }
}
