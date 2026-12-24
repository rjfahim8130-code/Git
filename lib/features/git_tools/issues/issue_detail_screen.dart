import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/github/github_api_ext2.dart';
import '../../../core/github/models_ext.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/theme/app_colors.dart';

class IssueDetailScreen extends ConsumerWidget {
  final int number; final GhIssue issue;
  const IssueDetailScreen({super.key, required this.number, required this.issue});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text('Issue #$number'), actions: [
        TextButton(onPressed: () async {
          final api = ref.read(apiProvider); final s = ref.read(sessionProvider);
          if (api == null || s == null) return;
          final newState = issue.state == 'open' ? 'closed' : 'open';
          await api.updateIssue(s.owner, s.repo, number, state: newState);
          if (context.mounted) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Marked $newState'))); Navigator.pop(context); }
        }, child: Text(issue.state == 'open' ? 'Close' : 'Reopen')),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(issue.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text('${issue.state} · ${issue.userLogin}', style: const TextStyle(color: AppColors.textSecondary)),
        if (issue.labels.isNotEmpty) ...[const SizedBox(height: 8), Wrap(spacing: 6, children: issue.labels.map((l) => Chip(label: Text(l, style: const TextStyle(fontSize: 11)))).toList())],
        if (issue.body != null) ...[const SizedBox(height: 16), Text(issue.body!)],
      ]),
    );
  }
}
