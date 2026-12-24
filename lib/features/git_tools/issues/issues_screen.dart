import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/github/github_api_ext2.dart';
import '../../../core/github/models_ext.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/providers/session_provider.dart';
import 'create_issue_screen.dart';
import 'issue_detail_screen.dart';

class IssuesScreen extends ConsumerStatefulWidget {
  const IssuesScreen({super.key});
  @override
  ConsumerState<IssuesScreen> createState() => _IssuesScreenState();
}

class _IssuesScreenState extends ConsumerState<IssuesScreen> {
  List<GhIssue> _items = []; bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final s = ref.read(sessionProvider); final api = ref.read(apiProvider);
    if (s == null || api == null) return;
    try {
      final list = await api.listIssues(s.owner, s.repo);
      if (mounted) setState(() { _items = list; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Issues'), actions: [
        IconButton(icon: const Icon(Icons.add), onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateIssueScreen()));
          await _load();
        }),
      ]),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : ListView.builder(itemCount: _items.length, itemBuilder: (_, i) {
            final it = _items[i];
            return ListTile(
              leading: Icon(it.state == 'open' ? Icons.error_outline : Icons.check_circle_outline, size: 20),
              title: Text('#${it.number} ${it.title}', maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${it.state} · ${it.userLogin}'),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => IssueDetailScreen(number: it.number, issue: it))),
            );
          }),
    );
  }
}
