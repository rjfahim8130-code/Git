import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/github/github_api_ext2.dart';
import '../../../core/github/models_ext.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/theme/app_colors.dart';

class PullRequestDetailScreen extends ConsumerStatefulWidget {
  final int number;
  const PullRequestDetailScreen({super.key, required this.number});
  @override
  ConsumerState<PullRequestDetailScreen> createState() => _PullRequestDetailScreenState();
}

class _PullRequestDetailScreenState extends ConsumerState<PullRequestDetailScreen> {
  GhPullRequest? _pr; bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final s = ref.read(sessionProvider); final api = ref.read(apiProvider);
    if (s == null || api == null) return;
    try {
      final pr = await api.getPullRequest(s.owner, s.repo, widget.number);
      if (mounted) setState(() { _pr = pr; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('PR #${widget.number}'), actions: [
        if (_pr != null && _pr!.state == 'open' && !_pr!.merged)
          TextButton(onPressed: () async {
            final api = ref.read(apiProvider); final s = ref.read(sessionProvider);
            if (api == null || s == null) return;
            try {
              await api.mergePullRequest(s.owner, s.repo, widget.number);
              if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Merged'))); await _load(); }
            } catch (e) {
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
            }
          }, child: const Text('Merge')),
      ]),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : _pr == null ? const Center(child: Text('Not found'))
        : ListView(padding: const EdgeInsets.all(16), children: [
            Text(_pr!.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('${_pr!.state} · ${_pr!.userLogin} · ${_pr!.headRef} → ${_pr!.baseRef}',
              style: const TextStyle(color: AppColors.textSecondary)),
            if (_pr!.body != null) ...[const SizedBox(height: 16), Text(_pr!.body!)],
          ]),
    );
  }
}
