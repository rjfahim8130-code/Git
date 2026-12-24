import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/github/github_api_ext2.dart';
import '../../../core/github/models_ext.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/theme/app_colors.dart';

class ReleasesScreen extends ConsumerStatefulWidget {
  const ReleasesScreen({super.key});
  @override
  ConsumerState<ReleasesScreen> createState() => _ReleasesScreenState();
}

class _ReleasesScreenState extends ConsumerState<ReleasesScreen> {
  List<GhRelease> _items = []; bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final s = ref.read(sessionProvider); final api = ref.read(apiProvider);
    if (s == null || api == null) return;
    try {
      final list = await api.listReleases(s.owner, s.repo);
      if (mounted) setState(() { _items = list; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Releases'), actions: [
        IconButton(icon: const Icon(Icons.add), onPressed: () async {
          final tagCtrl = TextEditingController(); final nameCtrl = TextEditingController();
          final bodyCtrl = TextEditingController(); var draft = false; var pre = false;
          final ok = await showDialog<bool>(context: context, builder: (c) => StatefulBuilder(builder: (c, setS) => AlertDialog(
            title: const Text('Create Release'),
            content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: tagCtrl, decoration: const InputDecoration(labelText: 'Tag')),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: bodyCtrl, decoration: const InputDecoration(labelText: 'Body'), maxLines: 3),
              SwitchListTile(title: const Text('Draft'), value: draft, onChanged: (v) => setS(() => draft = v)),
              SwitchListTile(title: const Text('Prerelease'), value: pre, onChanged: (v) => setS(() => pre = v)),
            ])),
            actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
              ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Create'))],
          )));
          if (ok != true || tagCtrl.text.trim().isEmpty) return;
          final s = ref.read(sessionProvider); final api = ref.read(apiProvider);
          if (s == null || api == null) return;
          try {
            await api.createRelease(o: s.owner, r: s.repo, tagName: tagCtrl.text.trim(),
              name: nameCtrl.text.trim().isEmpty ? null : nameCtrl.text.trim(),
              body: bodyCtrl.text.trim().isEmpty ? null : bodyCtrl.text.trim(), draft: draft, prerelease: pre);
            await _load();
          } catch (e) {
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
          }
        }),
      ]),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : ListView.builder(itemCount: _items.length, itemBuilder: (_, i) {
            final r = _items[i];
            return ListTile(
              leading: Icon(r.draft ? Icons.edit_note : Icons.new_releases_outlined, size: 20,
                color: r.prerelease ? AppColors.warning : null),
              title: Text(r.name.isEmpty ? r.tagName : r.name),
              subtitle: Text('${r.tagName}${r.draft ? ' · draft' : ''}${r.prerelease ? ' · pre' : ''}'),
            );
          }),
    );
  }
}
