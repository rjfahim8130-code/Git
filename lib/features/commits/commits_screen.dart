import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/github/models.dart';
import '../../core/providers/account_providers.dart';
import '../../core/providers/session_provider.dart';
import '../../core/widgets/empty_state.dart';
import 'commit_detail_screen.dart';

class CommitsScreen extends ConsumerStatefulWidget {
  const CommitsScreen({super.key});
  @override
  ConsumerState<CommitsScreen> createState() => _CommitsScreenState();
}

class _CommitsScreenState extends ConsumerState<CommitsScreen> {
  List<GhCommitSummary> _commits = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final s = ref.read(sessionProvider); final api = ref.read(apiProvider);
    if (s == null || api == null) return;
    try {
      final list = await api.listCommits(s.owner, s.repo, sha: s.branch);
      if (mounted) setState(() { _commits = list; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(sessionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Commits')),
      body: s == null ? const EmptyState(icon: Icons.history, title: 'No active repo')
        : _loading ? const Center(child: CircularProgressIndicator())
        : ListView.builder(itemCount: _commits.length, itemBuilder: (_, i) {
            final c = _commits[i];
            return ListTile(
              title: Text(c.message, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${c.authorLogin ?? c.authorName ?? ''} · ${c.sha.substring(0, 7)}'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CommitDetailScreen(sha: c.sha))),
            );
          }),
    );
  }
}
