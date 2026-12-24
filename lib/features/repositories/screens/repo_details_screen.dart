import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/github/github_api_ext.dart';
import '../../../core/github/models.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/confirm_dialog.dart';
import 'branches_screen.dart';

class RepoDetailsScreen extends ConsumerWidget {
  final GhRepo repo;
  const RepoDetailsScreen({super.key, required this.repo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(repo.name)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(repo.fullName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        if (repo.description != null) ...[const SizedBox(height: 6), Text(repo.description!, style: const TextStyle(color: AppColors.textSecondary))],
        const SizedBox(height: 16),
        ListTile(leading: const Icon(Icons.alt_route), title: const Text('Branches'),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BranchesScreen(repo: repo)))),
        ListTile(leading: const Icon(Icons.check_circle_outline), title: const Text('Set as Active'),
          onTap: () async {
            await ref.read(sessionProvider.notifier).set(owner: repo.owner, repo: repo.name, branch: repo.defaultBranch);
            if (context.mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Set as active'))); Navigator.pop(context); }
          }),
        ListTile(leading: const Icon(Icons.delete_outline, color: AppColors.danger), title: const Text('Delete Repository', style: TextStyle(color: AppColors.danger)),
          onTap: () async {
            final ok = await ConfirmDialog.show(context, title: 'Delete ${repo.fullName}?', message: 'This cannot be undone.', confirmLabel: 'Delete', destructive: true);
            if (!ok) return;
            final api = ref.read(apiProvider);
            if (api == null) return;
            try {
              await api.deleteRepo(repo.owner, repo.name);
              if (context.mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deleted'))); Navigator.pop(context); }
            } catch (e) {
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
            }
          }),
      ]),
    );
  }
}
