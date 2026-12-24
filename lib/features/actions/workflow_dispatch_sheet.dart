import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/github/github_api_ext3.dart';
import '../../core/github/models_actions.dart';
import '../../core/providers/account_providers.dart';
import '../../core/providers/session_provider.dart';

class WorkflowDispatchSheet {
  static Future<void> show(BuildContext context, WidgetRef ref) async {
    final session = ref.read(sessionProvider);
    final api = ref.read(apiProvider);
    if (session == null || api == null) return;
    List<GhWorkflow> workflows = [];
    try { workflows = await api.listWorkflows(session.owner, session.repo); } catch (_) {}
    if (!context.mounted) return;
    await showModalBottomSheet(context: context, builder: (c) => SafeArea(child: Column(
      mainAxisSize: MainAxisSize.min, children: [
        const ListTile(title: Text('Dispatch Workflow', style: TextStyle(fontWeight: FontWeight.bold))),
        if (workflows.isEmpty) const ListTile(title: Text('No workflows found'))
        else ...workflows.map((w) => ListTile(title: Text(w.name), subtitle: Text(w.path),
          onTap: () async {
            Navigator.pop(c);
            try {
              await api.dispatchWorkflow(o: session.owner, r: session.repo, workflowId: w.id, ref: session.branch);
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Dispatched ${w.name}')));
            } catch (e) {
              if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
            }
          })),
      ],
    )));
  }
}
