import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/github/models.dart';
import '../../core/providers/account_providers.dart';
import '../../core/providers/session_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/path_utils.dart';
import '../../core/utils/zip_import.dart';
import '../../core/widgets/empty_state.dart';
import 'data/upload_repository.dart';
import 'providers/upload_providers.dart';

class UploadScreen extends ConsumerStatefulWidget {
  const UploadScreen({super.key});
  @override
  ConsumerState<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends ConsumerState<UploadScreen> {
  List<PushFile> _files = [];
  bool _pushing = false;
  double _progress = 0;
  String? _status;

  Future<void> _pickZip() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['zip'], withData: true);
    if (r == null || r.files.isEmpty) return;
    final bytes = r.files.first.bytes;
    if (bytes == null) return;
    try {
      final imported = ZipImporter.import(Uint8List.fromList(bytes));
      setState(() => _files = imported.map((f) => PushFile(path: f.path, bytes: f.bytes)).toList());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> _pickFiles() async {
    final r = await FilePicker.platform.pickFiles(allowMultiple: true, withData: true);
    if (r == null || r.files.isEmpty) return;
    final list = <PushFile>[];
    for (final f in r.files) {
      if (f.bytes == null) continue;
      final path = PathUtils.tryNormalize(f.name);
      if (path == null) continue;
      list.add(PushFile(path: path, bytes: Uint8List.fromList(f.bytes!)));
    }
    setState(() => _files = list);
  }

  Future<void> _push() async {
    final session = ref.read(sessionProvider);
    final repo = ref.read(uploadRepositoryProvider);
    if (session == null || repo == null || _files.isEmpty) return;
    final msgCtrl = TextEditingController(text: 'Update via Gito');
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Commit message'), content: TextField(controller: msgCtrl),
      actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
        ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Push'))],
    ));
    if (ok != true) return;
    setState(() { _pushing = true; _progress = 0; _status = 'Planning…'; });
    try {
      final result = await repo.push(
        owner: session.owner, repo: session.repo, branch: session.branch,
        files: _files, message: msgCtrl.text.trim().isEmpty ? 'Update via Gito' : msgCtrl.text.trim(),
        onProgress: (p, s) { if (mounted) setState(() { _progress = p; _status = s; }); },
      );
      if (mounted) {
        setState(() { _pushing = false; _files = []; _status = null; });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Pushed ${result.fileCount} files · ${result.commitSha.substring(0, 7)}')));
      }
    } catch (e) {
      if (mounted) { setState(() { _pushing = false; _status = null; });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Push')),
      body: session == null
        ? const EmptyState(icon: Icons.folder_off, title: 'No active repo', subtitle: 'Select a repository from the Repos tab first.')
        : Column(children: [
            Container(width: double.infinity, padding: const EdgeInsets.all(12), color: AppColors.surfaceDark,
              child: Text('${session.fullName} · ${session.branch}', style: const TextStyle(fontWeight: FontWeight.w600))),
            if (_pushing) ...[
              LinearProgressIndicator(value: _progress > 0 ? _progress : null),
              if (_status != null) Padding(padding: const EdgeInsets.all(8), child: Text(_status!, style: const TextStyle(fontSize: 12))),
            ],
            Expanded(child: _files.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  ElevatedButton.icon(onPressed: _pickZip, icon: const Icon(Icons.folder_zip), label: const Text('Pick ZIP')),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(onPressed: _pickFiles, icon: const Icon(Icons.attach_file), label: const Text('Pick Files')),
                ]))
              : ListView.builder(itemCount: _files.length, itemBuilder: (_, i) {
                  final f = _files[i];
                  return ListTile(dense: true, title: Text(f.path, style: const TextStyle(fontSize: 13)),
                    subtitle: Text('${f.bytes.length} bytes', style: const TextStyle(fontSize: 11)),
                    trailing: IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => setState(() => _files.removeAt(i))));
                })),
            if (_files.isNotEmpty)
              SafeArea(child: Padding(padding: const EdgeInsets.all(12), child: SizedBox(width: double.infinity,
                child: ElevatedButton(onPressed: _pushing ? null : _push,
                  child: Text(_pushing ? 'Pushing…' : 'Review & Push (${_files.length})'))))),
          ]),
    );
  }
}
