import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/github/github_api.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';

class FileEditorScreen extends ConsumerStatefulWidget {
  final String path;
  const FileEditorScreen({super.key, required this.path});

  @override
  ConsumerState<FileEditorScreen> createState() => _FileEditorScreenState();
}

class _FileEditorScreenState extends ConsumerState<FileEditorScreen> {
  final _ctrl = TextEditingController();
  String? _sha;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  bool _binary = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final api = ref.read(apiProvider);
    final t = ref.read(sessionTargetProvider);
    if (api == null || t == null) {
      setState(() {
        _loading = false;
        _error = 'No repo selected';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final file = await api.getFileContent(
        owner: t.owner,
        repo: t.repo,
        path: widget.path,
        ref: t.branch,
      );
      if (file == null) {
        setState(() {
          _loading = false;
          _error = 'File not found';
        });
        return;
      }
      // Heuristic: too many null bytes = binary
      if (file.content.contains('\u0000')) {
        setState(() {
          _binary = true;
          _loading = false;
          _sha = file.sha;
        });
        return;
      }
      setState(() {
        _ctrl.text = file.content;
        _sha = file.sha;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = GitHubApi.friendlyError(e);
      });
    }
  }

  Future<void> _save() async {
    final api = ref.read(apiProvider);
    final t = ref.read(sessionTargetProvider);
    if (api == null || t == null || _binary) return;
    final msg = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final c = TextEditingController(text: 'Update ${widget.path}');
        return AlertDialog(
          backgroundColor: AppColors.surfaceDark,
          title: const Text('Commit message'),
          content: TextField(controller: c, autofocus: true),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, c.text.trim()),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
    if (msg == null || msg.isEmpty) return;
    setState(() => _saving = true);
    try {
      await api.putFileContent(
        owner: t.owner,
        repo: t.repo,
        path: widget.path,
        content: _ctrl.text,
        message: msg,
        branch: t.branch,
        sha: _sha,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved & committed')),
        );
        await _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(GitHubApi.friendlyError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.path, style: const TextStyle(fontSize: 14)),
        actions: [
          if (!_binary && !_loading)
            IconButton(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _binary
                  ? const Center(
                      child: Text(
                        'Binary file — open on GitHub to edit.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  : TextField(
                      controller: _ctrl,
                      maxLines: null,
                      expands: true,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        height: 1.4,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
    );
  }
}
