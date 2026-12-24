import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import '../../core/github/github_api_ext3.dart';
import '../../core/github/models_actions.dart';
import '../../core/providers/account_providers.dart';
import '../../core/providers/session_provider.dart';
import '../../core/storage/db/app_database.dart';
import '../../core/storage/db/dao/downloads_dao.dart';
import '../../core/storage/file_store.dart';
import '../../core/theme/app_colors.dart';

class RunDetailScreen extends ConsumerStatefulWidget {
  final int runId;
  const RunDetailScreen({super.key, required this.runId});
  @override
  ConsumerState<RunDetailScreen> createState() => _RunDetailScreenState();
}

class _RunDetailScreenState extends ConsumerState<RunDetailScreen> {
  GhWorkflowRun? _run; List<GhWorkflowJob> _jobs = []; List<GhArtifact> _artifacts = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final session = ref.read(sessionProvider);
    final api = ref.read(apiProvider);
    if (session == null || api == null) return;
    try {
      final run = await api.getWorkflowRun(session.owner, session.repo, widget.runId);
      final jobs = await api.listRunJobs(session.owner, session.repo, widget.runId);
      final arts = await api.listRunArtifacts(session.owner, session.repo, widget.runId);
      if (mounted) setState(() { _run = run; _jobs = jobs; _artifacts = arts; _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_run?.name ?? 'Run #${widget.runId}'), actions: [
        if (_run?.isRunning == true) IconButton(icon: const Icon(Icons.cancel_outlined), onPressed: () async {
          final api = ref.read(apiProvider); final s = ref.read(sessionProvider);
          if (api == null || s == null) return;
          await api.cancelRun(s.owner, s.repo, widget.runId); await _load();
        }),
        IconButton(icon: const Icon(Icons.replay), onPressed: () async {
          final api = ref.read(apiProvider); final s = ref.read(sessionProvider);
          if (api == null || s == null) return;
          await api.rerunRun(s.owner, s.repo, widget.runId); await _load();
        }),
      ]),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : ListView(padding: const EdgeInsets.all(12), children: [
            if (_run != null) Text('${_run!.status}${_run!.conclusion != null ? ' · ${_run!.conclusion}' : ''}',
              style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            const Text('Jobs', style: TextStyle(fontWeight: FontWeight.bold)),
            ..._jobs.map((j) => ExpansionTile(
              title: Text(j.name), subtitle: Text('${j.status}${j.conclusion != null ? ' · ${j.conclusion}' : ''}'),
              children: j.steps.map((s) => ListTile(dense: true, title: Text(s.name, style: const TextStyle(fontSize: 13)),
                trailing: Text(s.conclusion ?? s.status, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)))).toList(),
            )),
            if (_artifacts.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text('Artifacts', style: TextStyle(fontWeight: FontWeight.bold)),
              ..._artifacts.map((a) => ListTile(
                leading: const Icon(Icons.inventory_2_outlined), title: Text(a.name),
                subtitle: Text('${(a.sizeInBytes / 1024).toStringAsFixed(1)} KB'),
                onTap: a.expired ? null : () async {
                  final api = ref.read(apiProvider); final s = ref.read(sessionProvider);
                  if (api == null || s == null) return;
                  try {
                    final bytes = await api.downloadArtifactZip(s.owner, s.repo, a.id);
                    final file = await FileStore.saveArtifact(repoFullName: s.fullName, artifactName: a.name, bytes: bytes);
                    await DownloadsDao(AppDatabase.instance).add(repoFullName: s.fullName, runId: widget.runId,
                      artifactId: a.id, artifactName: a.name, filePath: file.path, sizeBytes: bytes.length);
                    if (mounted) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved: ${file.path}')));
                      await OpenFilex.open(file.path); }
                  } catch (e) {
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                  }
                },
              )),
            ],
          ]),
    );
  }
}
