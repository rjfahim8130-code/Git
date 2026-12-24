import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/github/github_api_ext2.dart';
import '../../../core/github/models_ext.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/providers/session_provider.dart';
import '../../../core/widgets/diff_viewer.dart';

class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({super.key});
  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  final _base = TextEditingController(text: 'main');
  final _head = TextEditingController();
  GhCompareResult? _result; bool _loading = false;

  Future<void> _compare() async {
    final s = ref.read(sessionProvider); final api = ref.read(apiProvider);
    if (s == null || api == null) return;
    setState(() { _loading = true; _result = null; });
    try {
      final r = await api.compare(s.owner, s.repo, _base.text.trim(), _head.text.trim());
      if (mounted) setState(() { _result = r; _loading = false; });
    } catch (e) {
      if (mounted) { setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Compare')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _base, decoration: const InputDecoration(labelText: 'Base')),
        const SizedBox(height: 8),
        TextField(controller: _head, decoration: const InputDecoration(labelText: 'Head')),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: _loading ? null : _compare, child: Text(_loading ? 'Comparing…' : 'Compare')),
        if (_result != null) ...[
          const SizedBox(height: 16),
          Text('${_result!.status} · ${_result!.aheadBy} ahead · ${_result!.behindBy} behind · ${_result!.totalCommits} commits · ${_result!.files.length} files'),
          const SizedBox(height: 8),
          ..._result!.files.map((f) => ExpansionTile(
            title: Text(f.filename, style: const TextStyle(fontSize: 13)),
            subtitle: Text('${f.status} · +${f.additions} −${f.deletions}'),
            children: [if (f.patch != null) DiffViewer(patch: f.patch!)],
          )),
        ],
      ]),
    );
  }
}
