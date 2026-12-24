import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/github/github_api_ext2.dart';
import '../../../core/providers/account_providers.dart';
import '../../../core/providers/session_provider.dart';

class CreatePrScreen extends ConsumerStatefulWidget {
  const CreatePrScreen({super.key});
  @override
  ConsumerState<CreatePrScreen> createState() => _CreatePrScreenState();
}

class _CreatePrScreenState extends ConsumerState<CreatePrScreen> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _head = TextEditingController();
  final _base = TextEditingController(text: 'main');
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create PR')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
        const SizedBox(height: 12),
        TextField(controller: _head, decoration: const InputDecoration(labelText: 'Head branch')),
        const SizedBox(height: 12),
        TextField(controller: _base, decoration: const InputDecoration(labelText: 'Base branch')),
        const SizedBox(height: 12),
        TextField(controller: _body, decoration: const InputDecoration(labelText: 'Body'), maxLines: 5),
        const SizedBox(height: 20),
        ElevatedButton(onPressed: _saving ? null : () async {
          final api = ref.read(apiProvider); final s = ref.read(sessionProvider);
          if (api == null || s == null) return;
          setState(() => _saving = true);
          try {
            await api.createPullRequest(o: s.owner, r: s.repo, title: _title.text, head: _head.text, base: _base.text, body: _body.text);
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
