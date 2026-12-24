import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/account_providers.dart';
import '../../core/providers/session_provider.dart';
import '../../core/widgets/diff_viewer.dart';

class CommitDetailScreen extends ConsumerStatefulWidget {
  final String sha;
  const CommitDetailScreen({super.key, required this.sha});
  @override
  ConsumerState<CommitDetailScreen> createState() => _CommitDetailScreenState();
}

class _CommitDetailScreenState extends ConsumerState<CommitDetailScreen> {
  Map<String, dynamic>? _data; bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final s = ref.read(sessionProvider); final api = ref.read(apiProvider);
    if (s == null || api == null) return;
    try {
      final res = await api.dioExt.get('/repos/${s.owner}/${s.repo}/commits/${widget.sha}');
      if (mounted) setState(() { _data = Map<String, dynamic>.from(res.data as Map); _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.sha.substring(0, 7))),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : _data == null ? const Center(child: Text('Failed to load'))
        : ListView(children: [
            Padding(padding: const EdgeInsets.all(16), child: Text(
              (_data!['commit'] as Map?)?['message']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w600))),
            ...((_data!['files'] as List? ?? []).map((f) {
              final m = Map<String, dynamic>.from(f as Map);
              final patch = m['patch'] as String?;
              return ExpansionTile(
                title: Text(m['filename']?.toString() ?? '', style: const TextStyle(fontSize: 13)),
                subtitle: Text('${m['status']} · +${m['additions']} −${m['deletions']}', style: const TextStyle(fontSize: 11)),
                children: [if (patch != null) DiffViewer(patch: patch)],
              );
            })),
          ]),
    );
  }
}
