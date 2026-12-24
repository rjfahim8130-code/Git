import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/github/models.dart';
import '../../core/providers/account_providers.dart';
import '../../core/providers/session_provider.dart';
import '../../core/storage/db/app_database.dart';
import '../../core/storage/db/dao/tree_dao.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../editor/editor_screen.dart';

class ExplorerScreen extends ConsumerStatefulWidget {
  const ExplorerScreen({super.key});
  @override
  ConsumerState<ExplorerScreen> createState() => _ExplorerScreenState();
}

class _ExplorerScreenState extends ConsumerState<ExplorerScreen> {
  List<GhTreeItem> _items = [];
  bool _loading = false; String? _error; String _folder = ''; String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool force = false}) async {
    final session = ref.read(sessionProvider);
    final api = ref.read(apiProvider);
    if (session == null || api == null) { setState(() { _items = []; }); return; }
    setState(() { _loading = true; _error = null; });
    try {
      final dao = TreeDao(AppDatabase.instance);
      if (!force) {
        final cached = await dao.list(repoFullName: session.fullName, branch: session.branch, type: '');
        if (cached.isNotEmpty && mounted) { setState(() { _items = cached; _loading = false; }); }
      }
      final sha = await api.getBranchCommitSha(session.owner, session.repo, session.branch);
      final treeSha = await api.getCommitTreeSha(session.owner, session.repo, sha);
      final tree = await api.getRecursiveTree(session.owner, session.repo, treeSha);
      await dao.replaceTree(repoFullName: session.fullName, branch: session.branch, treeSha: treeSha, items: tree);
      if (mounted) setState(() { _items = tree; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = '$e'; _loading = false; });
    }
  }

  List<GhTreeItem> get _visible {
    final prefix = _folder.isEmpty ? '' : '$_folder/';
    final depth = _folder.isEmpty ? 0 : _folder.split('/').length;
    var list = _items.where((it) {
      if (_folder.isEmpty) return !it.path.contains('/');
      if (!it.path.startsWith(prefix)) return false;
      final rest = it.path.substring(prefix.length);
      return !rest.contains('/');
    }).toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = _items.where((it) => it.path.toLowerCase().contains(q) && it.type == 'blob').take(100).toList();
    }
    list.sort((a, b) {
      if (a.type != b.type) return a.type == 'tree' ? -1 : 1;
      return a.path.compareTo(b.path);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    if (session == null) return const EmptyState(icon: Icons.folder_off, title: 'No active repo', subtitle: 'Select a repo first.');
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 4), child: Row(children: [
        if (_folder.isNotEmpty) IconButton(icon: const Icon(Icons.arrow_back), onPressed: () {
          final parts = _folder.split('/');
          setState(() => _folder = parts.length <= 1 ? '' : parts.sublist(0, parts.length - 1).join('/'));
        }),
        Expanded(child: Text(_folder.isEmpty ? '/' : _folder, style: const TextStyle(fontWeight: FontWeight.w600))),
        IconButton(icon: const Icon(Icons.refresh), onPressed: () => _load(force: true)),
      ])),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
        child: TextField(decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search files…', isDense: true),
          onChanged: (v) => setState(() => _query = v))),
      Expanded(child: _loading && _items.isEmpty ? const Center(child: CircularProgressIndicator())
        : _error != null && _items.isEmpty ? Center(child: Text(_error!))
        : RefreshIndicator(onRefresh: () => _load(force: true), child: ListView.builder(
            itemCount: _visible.length,
            itemBuilder: (_, i) {
              final it = _visible[i];
              final name = it.path.contains('/') ? it.path.substring(it.path.lastIndexOf('/') + 1) : it.path;
              return ListTile(
                leading: Icon(it.type == 'tree' ? Icons.folder : Icons.insert_drive_file_outlined, size: 20, color: AppColors.textSecondary),
                title: Text(name, style: const TextStyle(fontSize: 14)),
                subtitle: it.type == 'blob' && it.size != null ? Text('${it.size} B', style: const TextStyle(fontSize: 11)) : null,
                onTap: () {
                  if (it.type == 'tree') setState(() => _folder = it.path);
                  else Navigator.push(context, MaterialPageRoute(builder: (_) => EditorScreen(
                    owner: session.owner, repo: session.repo, branch: session.branch, path: it.path)));
                },
              );
            },
          ))),
    ]);
  }
}
