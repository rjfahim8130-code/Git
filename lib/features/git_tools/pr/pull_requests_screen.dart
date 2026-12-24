import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/github/github_api_ext2.dart';
import '../../../core/github/models_ext.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/providers/session_provider.dart';
import 'create_pr_screen.dart';
import 'pull_request_detail_screen.dart';

class PullRequestsScreen extends ConsumerStatefulWidget {
  const PullRequestsScreen({super.key});
  @override
  ConsumerState<PullRequestsScreen> createState() => _PullRequestsScreenState();
}

class _PullRequestsScreenState extends ConsumerState<PullRequestsScreen> {
  List<GhPullRequest> _items = []; bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final s = ref.read(sessionProvider); final api = ref.read(apiProvider);
    if (s == null || api == null) return;
    try {
      final list = await api.listPullRequests(s.owner, s.repo);
      if (mounted) setState(() { _items = list; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pull Requests'), actions: [
        IconButton(icon: const Icon(Icons.add), onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const CreatePrScreen()));
          await _load();
        }),
      ]),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : ListView.builder(itemCount: _items.length, itemBuilder: (_, i) {
            final p = _items[i];
            return ListTile(
              leading: Icon(p.merged ? Icons.check_circle : Icons.merge_type, size: 20),
              title: Text('#${p.number} ${p.title}', maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${p.state} · ${p.userLogin} · ${p.headRef} → ${p.baseRef}'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PullRequestDetailScreen(number: p.number))),
            );
          }),
    );
  }
}
