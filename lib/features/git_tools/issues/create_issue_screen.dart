import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/github/github_api_ext2.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/providers/session_provider.dart';

class CreateIssueScreen extends ConsumerStatefulWidget {
  const CreateIssueScreen({super.key});
  @override
  ConsumerState<CreateIssueScreen> createState() => _CreateIssueScreenState();
}

class _CreateIssueScreenState extends ConsumerState<CreateIssueScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Issue')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
        const SizedBox(height: 12),
        TextField(controller: _body, decoration: const InputDecoration(labelText: 'Body'), maxLines: 8),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: _saving ? null : () async {
          final api = ref.read(apiProvider); final s = ref.read(sessionProvider);
          if (api == null || s == null) return;
          setState(() => _saving = true);
          try {
            await api.createIssue(o: s.owner, r: s.repo, title: _title.text, body: _body.text);
            if (mounted) Navigator.pop(context);
          } catch (e) {
            if (mounted) { setState(() => _saving = false);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); }
          }
        }, child: Text(_saving ? 'Creating…' : 'Create')),
      ]),
    );
  }
}
