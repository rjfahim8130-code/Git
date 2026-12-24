import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/github/github_api_ext3.dart';
import '../../core/github/models_actions.dart';
import '../../core/providers/account_providers.dart';
import '../../core/providers/session_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import 'run_detail_screen.dart';
import 'workflow_dispatch_sheet.dart';

class ActionsScreen extends ConsumerStatefulWidget {
  const ActionsScreen({super.key});
  @override
  ConsumerState<ActionsScreen> createState() => _ActionsScreenState();
}

class _ActionsScreenState extends ConsumerState<ActionsScreen> {
  List<GhWorkflowRun> _runs = [];
  bool _loading = false; String? _error;

  @override
  void initState() { super.initState(); WidgetsBinding.instance.addPostFrameCallback((_) => _load()); }

  Future<void> _load() async {
    final session = ref.read(sessionProvider);
    final api = ref.read(apiProvider);
    if (session == null || api == null) return;
    setState(() { _loading = true; _error = null; });
    try {
      final runs = await api.listWorkflowRuns(session.owner, session.repo);
      if (mounted) setState(() { _runs = runs; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = '$e'; _loading = false; });
    }
  }

  Color _statusColor(GhWorkflowRun r) {
    if (r.isRunning) return AppColors.accent;
    if (r.isSuccess) return AppColors.primary;
    if (r.isFailure) return AppColors.danger;
    return AppColors.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Builds'), actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        IconButton(icon: const Icon(Icons.play_arrow), onPressed: session == null ? null : () async {
          await WorkflowDispatchSheet.show(context, ref);
          await _load();
        }),
      ]),
      body: session == null
        ? const EmptyState(icon: Icons.play_circle_outline, title: 'No active repo')
        : _loading && _runs.isEmpty ? const Center(child: CircularProgressIndicator())
        : _error != null && _runs.isEmpty ? Center(child: Text(_error!))
        : RefreshIndicator(onRefresh: _load, child: ListView.builder(
            itemCount: _runs.length,
            itemBuilder: (_, i) {
              final r = _runs[i];
              return ListTile(
                leading: Icon(Icons.circle, size: 12, color: _statusColor(r)),
                title: Text(r.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text('#${r.runNumber} · ${r.status}${r.conclusion != null ? ' · ${r.conclusion}' : ''} · ${r.headBranch ?? ''}'),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RunDetailScreen(runId: r.id))),
              );
            },
          )),
    );
  }
}
