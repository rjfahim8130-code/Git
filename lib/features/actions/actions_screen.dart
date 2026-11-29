import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/github/github_api.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';

class ActionsScreen extends ConsumerStatefulWidget {
  const ActionsScreen({super.key});

  @override
  ConsumerState<ActionsScreen> createState() => _ActionsScreenState();
}

class _ActionsScreenState extends ConsumerState<ActionsScreen> {
  List<Map<String, dynamic>> _runs = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final api = ref.read(apiProvider);
    final t = ref.read(sessionTargetProvider);
    if (api == null || t == null) {
      setState(() {
        _error = 'Select account + repository first.';
        _runs = [];
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final runs = await api.listWorkflowRuns(owner: t.owner, repo: t.repo);
      setState(() {
        _runs = runs;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = GitHubApi.friendlyError(e);
      });
    }
  }

  Color _statusColor(String? s) {
    switch (s) {
      case 'success':
        return AppColors.primary;
      case 'failure':
        return AppColors.danger;
      case 'in_progress':
      case 'queued':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  Future<void> _downloadApk(Map<String, dynamic> run) async {
    final api = ref.read(apiProvider);
    final t = ref.read(sessionTargetProvider);
    if (api == null || t == null) return;
    final id = run['id'];
    if (id == null) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final arts = await api.listRunArtifacts(
        owner: t.owner,
        repo: t.repo,
        runId: id is int ? id : int.parse('$id'),
      );
      if (arts.isEmpty) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No artifacts on this run')),
          );
        }
        return;
      }
      final art = arts.firstWhere(
        (a) =>
            '${a['name']}'.toLowerCase().contains('apk') ||
            '${a['name']}'.toLowerCase().contains('gito'),
        orElse: () => arts.first,
      );
      final aid = art['id'];
      final bytes = await api.downloadArtifactZip(
        owner: t.owner,
        repo: t.repo,
        artifactId: aid is int ? aid : int.parse('$aid'),
      );
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${art['name'] ?? 'artifact'}.zip');
      await file.writeAsBytes(bytes);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Artifact saved:\n${file.path}')),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(GitHubApi.friendlyError(e))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(sessionTargetProvider);
    ref.listen(sessionTargetProvider, (_, __) => _load());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Actions / Builds'),
        actions: [
          IconButton(
              onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (t != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                '${t.fullName} · builds',
                style:
                    const TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(_error!, textAlign: TextAlign.center),
                        ),
                      )
                    : _runs.isEmpty
                        ? const Center(
                            child: Text('No workflow runs',
                                style:
                                    TextStyle(color: AppColors.textSecondary)),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(12),
                            itemCount: _runs.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (_, i) {
                              final run = _runs[i];
                              final status =
                                  '${run['conclusion'] ?? run['status'] ?? ''}';
                              final name = '${run['name'] ?? 'Workflow'}';
                              final branch = '${run['head_branch'] ?? ''}';
                              final num = run['run_number'];
                              return Material(
                                color: AppColors.cardDark,
                                borderRadius: BorderRadius.circular(12),
                                child: ListTile(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: const BorderSide(
                                        color: AppColors.borderDark),
                                  ),
                                  leading: Icon(Icons.circle,
                                      size: 12, color: _statusColor(status)),
                                  title: Text('$name  #$num',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                  subtitle: Text('$status · $branch',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary)),
                                  trailing: IconButton(
                                    tooltip: 'Download artifact ZIP',
                                    icon: const Icon(Icons.download_outlined),
                                    onPressed: () => _downloadApk(run),
                                  ),
                                  onTap: () {
                                    final url = run['html_url']?.toString();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(url ?? status),
                                        duration: const Duration(seconds: 4),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
