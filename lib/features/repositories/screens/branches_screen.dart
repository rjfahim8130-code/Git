import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/github/github_api_ext.dart';
import '../../../core/github/models.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/confirm_dialog.dart';

class BranchesScreen extends ConsumerStatefulWidget {
  final GhRepo repo;
  const BranchesScreen({super.key, required this.repo});
  @override
  ConsumerState<BranchesScreen> createState() => _BranchesScreenState();
}

class _BranchesScreenState extends ConsumerState<BranchesScreen> {
  List<GhBranch> _branches = [];
  bool _loading = true; String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final api = ref.read(apiProvider);
    if (api == null) return;
    setState(() { _loading = true; _error = null; });
    try {
      final list = await api.listBranches(widget.repo.owner, widget.repo.name);
      if (mounted) setState(() { _branches = list; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = '$e'; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Branches · ${widget.repo.name}'), actions: [
        IconButton(icon: const Icon(Icons.add), onPressed: () async {
          final ctrl = TextEditingController();
          final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
            title: const Text('New Branch'), content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Branch name')),
            actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
              ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Create'))],
          ));
          if (ok != true || ctrl.text.trim().isEmpty) return;
          final api = ref.read(apiProvider);
          if (api == null) return;
          try {
            final sha = await api.getBranchCommitSha(widget.repo.owner, widget.repo.name, widget.repo.defaultBranch);
            await api.createBranch(o: widget.repo.owner, r: widget.repo.name, branch: ctrl.text.trim(), fromSha: sha);
            await _load();
          } catch (e) {
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
          }
        }),
      ]),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : _error != null ? Center(child: Text(_error!))
        : ListView.builder(itemCount: _branches.length, itemBuilder: (_, i) {
            final b = _branches[i];
            return ListTile(
              leading: Icon(b.protected ? Icons.shield_outlined : Icons.alt_route, size: 20),
              title: Text(b.name), subtitle: Text(b.sha?.substring(0, 7) ?? '', style: const TextStyle(fontFamily: 'monospace')),
              onTap: () async {
                await ref.read(sessionProvider.notifier).set(owner: widget.repo.owner, repo: widget.repo.name, branch: b.name);
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Switched to ${b.name}')));
              },
              trailing: b.protected ? null : IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                onPressed: () async {
                  final ok = await ConfirmDialog.show(context, title: 'Delete branch ${b.name}?', message: 'This cannot be undone.', confirmLabel: 'Delete', destructive: true);
                  if (!ok) return;
                  final api = ref.read(apiProvider);
                  if (api == null) return;
                  try { await api.deleteBranch(widget.repo.owner, widget.repo.name, b.name); await _load(); }
                  catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); }
                }),
            );
          }),
    );
  }
}
