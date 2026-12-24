import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/github/github_api_ext2.dart';
import '../../../core/github/models_ext.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/providers/session_provider.dart';

class TagsScreen extends ConsumerStatefulWidget {
  const TagsScreen({super.key});
  @override
  ConsumerState<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends ConsumerState<TagsScreen> {
  List<GhTag> _tags = []; bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final s = ref.read(sessionProvider); final api = ref.read(apiProvider);
    if (s == null || api == null) return;
    try {
      final list = await api.listTags(s.owner, s.repo);
      if (mounted) setState(() { _tags = list; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tags'), actions: [
        IconButton(icon: const Icon(Icons.add), onPressed: () async {
          final nameCtrl = TextEditingController();
          final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
            title: const Text('Create Tag'), content: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Tag name')),
            actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
              ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Create'))],
          ));
          if (ok != true || nameCtrl.text.trim().isEmpty) return;
          final s = ref.read(sessionProvider); final api = ref.read(apiProvider);
          if (s == null || api == null) return;
          try {
            final sha = await api.getBranchCommitSha(s.owner, s.repo, s.branch);
            await api.createTag(o: s.owner, r: s.repo, tag: nameCtrl.text.trim(), sha: sha);
            await _load();
          } catch (e) {
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
          }
        }),
      ]),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : ListView.builder(itemCount: _tags.length, itemBuilder: (_, i) {
            final t = _tags[i];
            return ListTile(leading: const Icon(Icons.local_offer_outlined, size: 20),
              title: Text(t.name), subtitle: Text(t.commitSha?.substring(0, 7) ?? ''));
          }),
    );
  }
}
