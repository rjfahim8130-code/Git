import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/github/models.dart';
import '../../core/providers/account_providers.dart';
import '../../core/providers/session_provider.dart';
import '../../core/storage/db/app_database.dart';
import '../../core/storage/db/dao/repos_dao.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/rate_banner.dart';
import 'screens/repo_details_screen.dart';
import 'widgets/create_repo_dialog.dart';

class RepositoriesScreen extends ConsumerStatefulWidget {
  const RepositoriesScreen({super.key});
  @override
  ConsumerState<RepositoriesScreen> createState() => _RepositoriesScreenState();
}

class _RepositoriesScreenState extends ConsumerState<RepositoriesScreen> {
  List<GhRepo> _repos = [];
  Set<String> _favorites = {};
  bool _loading = false; String? _error; String _query = '';
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool force = false}) async {
    final api = ref.read(apiProvider);
    final account = ref.read(activeAccountProvider);
    if (api == null || account == null) { setState(() { _repos = []; _error = null; }); return; }
    setState(() { _loading = true; _error = null; });
    try {
      final dao = ReposDao(AppDatabase.instance);
      if (!force) {
        final cached = await dao.listByAccount(account.id);
        if (cached.isNotEmpty && mounted) setState(() { _repos = cached; _loading = false; });
      }
      final remote = await api.listRepos();
      await dao.upsertAll(account.id, remote);
      _favorites = await dao.favoriteFullNames();
      if (mounted) setState(() { _repos = remote; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  List<GhRepo> get _filtered {
    var list = List<GhRepo>.from(_repos);
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list.where((r) => r.fullName.toLowerCase().contains(q) || (r.description ?? '').toLowerCase().contains(q)).toList();
    }
    list.sort((a, b) {
      final af = _favorites.contains(a.fullName) ? 0 : 1;
      final bf = _favorites.contains(b.fullName) ? 0 : 1;
      if (af != bf) return af - bf;
      return (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0));
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(activeAccountProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Repositories'), actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: () => _load(force: true)),
        IconButton(icon: const Icon(Icons.add), onPressed: () async {
          final created = await CreateRepoDialog.show(context, ref);
          if (created) _load(force: true);
        }),
      ]),
      body: Column(children: [
        const RateBanner(),
        Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: TextField(controller: _searchCtrl,
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search repos…', isDense: true),
            onChanged: (v) => setState(() => _query = v))),
        Expanded(child: account == null
          ? const EmptyState(icon: Icons.person_off_outlined, title: 'No account', subtitle: 'Add a GitHub account first.')
          : _loading && _repos.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : _error != null && _repos.isEmpty
              ? ErrorState(message: _error!, onRetry: () => _load(force: true))
              : _filtered.isEmpty
                ? const EmptyState(icon: Icons.folder_off_outlined, title: 'No repositories')
                : RefreshIndicator(onRefresh: () => _load(force: true), child: ListView.builder(
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) {
                      final r = _filtered[i];
                      final fav = _favorites.contains(r.fullName);
                      return ListTile(
                        leading: Icon(r.private ? Icons.lock_outline : Icons.public, size: 20, color: AppColors.textSecondary),
                        title: Text(r.fullName, maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(r.description ?? r.defaultBranch, maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: IconButton(icon: Icon(fav ? Icons.star : Icons.star_border, color: fav ? AppColors.warning : null),
                          onPressed: () async {
                            final dao = ReposDao(AppDatabase.instance);
                            await dao.setFavorite(r.fullName, !fav);
                            final f = await dao.favoriteFullNames();
                            if (mounted) setState(() => _favorites = f);
                          }),
                        onTap: () async {
                          await ref.read(sessionProvider.notifier).set(owner: r.owner, repo: r.name, branch: r.defaultBranch);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Active: ${r.fullName}')));
                          }
                        },
                        onLongPress: () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => RepoDetailsScreen(repo: r))),
                      );
                    },
                  ))),
      ]),
    );
  }
}
