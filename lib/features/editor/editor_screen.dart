import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/account_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/markdown_preview.dart';

class EditorScreen extends ConsumerStatefulWidget {
  final String owner, repo, branch, path;
  const EditorScreen({super.key, required this.owner, required this.repo, required this.branch, required this.path});
  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  final _ctrl = TextEditingController();
  String? _sha; bool _loading = true; bool _saving = false; bool _preview = false; bool _dirty = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final api = ref.read(apiProvider);
    if (api == null) return;
    try {
      final content = await api.getFileContent(o: widget.owner, r: widget.repo, path: widget.path, ref: widget.branch);
      if (mounted) {
        _ctrl.text = content?.content ?? '';
        _sha = content?.sha;
        setState(() => _loading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    final api = ref.read(apiProvider);
    if (api == null) return;
    final msgCtrl = TextEditingController(text: 'Update ${widget.path}');
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Commit message'), content: TextField(controller: msgCtrl),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
        ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Save'))],
    ));
    if (ok != true) return;
    setState(() => _saving = true);
    try {
      await api.putFileContent(o: widget.owner, r: widget.repo, path: widget.path,
        content: _ctrl.text, message: msgCtrl.text, branch: widget.branch, sha: _sha);
      if (mounted) { setState(() { _saving = false; _dirty = false; });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved'))); Navigator.pop(context); }
    } catch (e) {
      if (mounted) { setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMd = widget.path.toLowerCase().endsWith('.md');
    return Scaffold(
      appBar: AppBar(title: Text(widget.path, style: const TextStyle(fontSize: 14)), actions: [
        if (isMd) IconButton(icon: Icon(_preview ? Icons.edit : Icons.preview), onPressed: () => setState(() => _preview = !_preview)),
        IconButton(icon: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_outlined),
          onPressed: _saving || !_dirty ? null : _save),
      ]),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : _preview ? MarkdownPreview(data: _ctrl.text)
        : TextField(controller: _ctrl, maxLines: null, expands: true,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(12)),
            onChanged: (_) { if (!_dirty) setState(() => _dirty = true); }),
    );
  }
}
