import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/github/github_api.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/zip_import.dart';

class UploadScreen extends ConsumerStatefulWidget {
  const UploadScreen({super.key});

  @override
  ConsumerState<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends ConsumerState<UploadScreen> {
  List<PushFile> _files = [];
  String? _sourceName;
  final _msgCtrl = TextEditingController(text: 'Update from mobile');
  final _targetCtrl = TextEditingController();
  bool _stripRoot = true;
  bool _busy = false;
  String _progress = '';
  double? _progressValue;

  void _toast(String m) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  String _normalizeTarget(String raw) {
    var t = raw.trim().replaceAll('\\', '/');
    while (t.startsWith('/')) t = t.substring(1);
    if (t.endsWith('/')) t = t.substring(0, t.length - 1);
    return t;
  }

  List<PushFile> _withTargetPrefix(List<PushFile> files) {
    final prefix = _normalizeTarget(_targetCtrl.text);
    if (prefix.isEmpty) return files;
    return files
        .map((f) => PushFile(
              path: '$prefix/${f.path}'.replaceAll('//', '/'),
              bytes: f.bytes,
            ))
        .toList();
  }

  Future<void> _pickZip() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
      withData: true,
    );
    if (res == null || res.files.isEmpty) return;
    final f = res.files.first;
    final bytes = f.bytes;
    if (bytes == null) {
      _toast('Could not read ZIP');
      return;
    }
    try {
      final result = ZipImporter.fromBytes(
        Uint8List.fromList(bytes),
        stripRootFolder: _stripRoot,
      );
      setState(() {
        _files = result.files;
        _sourceName = f.name;
      });
    } catch (e) {
      _toast('$e');
    }
  }

  Future<void> _pickFiles() async {
    final res = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withData: true,
    );
    if (res == null || res.files.isEmpty) return;
    final list = <PushFile>[];
    for (final f in res.files) {
      if (f.bytes == null || f.name.isEmpty) continue;
      // Prefer relative path if picker provides path under a folder
      var rel = f.name;
      if (f.path != null && f.path!.contains('/')) {
        // keep basename only for multi file from gallery; user sets target folder
        rel = p.basename(f.path!);
      }
      list.add(PushFile(path: rel, bytes: Uint8List.fromList(f.bytes!)));
    }
    if (list.isEmpty) {
      _toast('No readable files');
      return;
    }
    setState(() {
      _files = list;
      _sourceName = '${list.length} file(s)';
    });
  }

  Future<void> _pickFolder() async {
    final dirPath = await FilePicker.platform.getDirectoryPath();
    if (dirPath == null) return;
    final root = Directory(dirPath);
    if (!await root.exists()) {
      _toast('Folder not found / no permission');
      return;
    }
    final list = <PushFile>[];
    final rootName = p.basename(dirPath);
    await for (final entity in root.list(recursive: true, followLinks: false)) {
      if (entity is! File) continue;
      var rel = p.relative(entity.path, from: dirPath).replaceAll('\\', '/');
      if (rel.contains('..')) continue;
      final base = p.basename(rel).toLowerCase();
      if (base == '.ds_store' || base == 'thumbs.db') continue;
      if (rel.contains('__MACOSX/')) continue;
      try {
        final bytes = await entity.readAsBytes();
        // Keep folder name as top segment (e.g. lib/...)
        final path = '$rootName/$rel'.replaceAll('//', '/');
        list.add(PushFile(path: path, bytes: Uint8List.fromList(bytes)));
      } catch (_) {}
    }
    list.sort((a, b) => a.path.compareTo(b.path));
    if (list.isEmpty) {
      _toast(
        'Folder empty or blocked. Android may limit folder access — try ZIP instead.',
      );
      return;
    }
    setState(() {
      _files = list;
      _sourceName = 'Folder: $rootName (${list.length} files)';
    });
  }

  Future<void> _pickRepo() async {
    final api = ref.read(apiProvider);
    if (api == null) {
      _toast('Add a GitHub account first');
      return;
    }
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
    try {
      final repos = await api.listRepos();
      if (!mounted) return;
      Navigator.pop(context);
      final selected = await showModalBottomSheet<GhRepo>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.surfaceDark,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        builder: (ctx) {
          var q = '';
          return StatefulBuilder(
            builder: (ctx, setM) {
              final filtered = q.isEmpty
                  ? repos
                  : repos
                      .where((r) =>
                          r.fullName.toLowerCase().contains(q.toLowerCase()))
                      .toList();
              return SizedBox(
                height: MediaQuery.of(ctx).size.height * 0.75,
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderDark,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text('Select repository',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TextField(
                        decoration: const InputDecoration(
                          hintText: 'Search…',
                          prefixIcon: Icon(Icons.search),
                        ),
                        onChanged: (v) => setM(() => q = v),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final r = filtered[i];
                          return ListTile(
                            leading: Icon(
                              r.private ? Icons.lock_outline : Icons.public,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                            title: Text(r.fullName,
                                style: const TextStyle(fontSize: 14)),
                            onTap: () => Navigator.pop(ctx, r),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
      if (selected == null) return;
      // load branches
      final branches =
          await api.listBranches(selected.owner, selected.name);
      final branch = branches.contains(selected.defaultBranch)
          ? selected.defaultBranch
          : (branches.isNotEmpty ? branches.first : 'main');
      await ref.read(sessionTargetProvider.notifier).set(
            owner: selected.owner,
            repo: selected.name,
            branch: branch,
          );
      if (branches.length > 1 && mounted) {
        final b = await showDialog<String>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: const Text('Branch'),
            children: branches
                .map((x) => SimpleDialogOption(
                      onPressed: () => Navigator.pop(ctx, x),
                      child: Text(x),
                    ))
                .toList(),
          ),
        );
        if (b != null) {
          await ref.read(sessionTargetProvider.notifier).setBranch(b);
        }
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        _toast(GitHubApi.friendlyError(e));
      }
    }
  }

  Future<void> _push() async {
    final api = ref.read(apiProvider);
    final target = ref.read(sessionTargetProvider);
    if (api == null) {
      _toast('Select a GitHub account');
      return;
    }
    if (target == null) {
      _toast('Select a repository');
      return;
    }
    if (_files.isEmpty) {
      _toast('Pick ZIP, files, or folder first');
      return;
    }
    final toPush = _withTargetPrefix(_files);
    final msg =
        _msgCtrl.text.trim().isEmpty ? 'Update from mobile' : _msgCtrl.text.trim();

    setState(() {
      _busy = true;
      _progress = 'Starting…';
      _progressValue = 0;
    });

    try {
      final sha = await api.pushFilesSingleCommit(
        owner: target.owner,
        repo: target.repo,
        branch: target.branch,
        message: msg,
        files: toPush,
        onProgress: (s) {
          if (!mounted) return;
          setState(() {
            _progress = s;
            final m = RegExp(r'blob (\d+)/(\d+)').firstMatch(s);
            if (m != null) {
              _progressValue =
                  int.parse(m.group(1)!) / int.parse(m.group(2)!);
            }
          });
        },
      );
      if (!mounted) return;
      _toast('Pushed · ${sha.substring(0, 7)} · ${toPush.length} files');
      setState(() {
        _files = [];
        _sourceName = null;
        _progress = '';
        _progressValue = null;
      });
    } catch (e) {
      _toast(GitHubApi.friendlyError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final target = ref.watch(sessionTargetProvider);
    final account = ref.watch(activeAccountProvider);

    final preview = _withTargetPrefix(_files);

    return Scaffold(
      appBar: AppBar(title: const Text('Push')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Account + repo switcher
          Material(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _busy ? null : _pickRepo,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderDark),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cloud_done, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            account?.login ?? account?.label ?? 'No account',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            target == null
                                ? 'Tap to select repository'
                                : '${target.fullName} · ${target.branch}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.expand_more, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _targetCtrl,
            enabled: !_busy,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Target folder in repo (optional)',
              hintText: 'e.g. lib  or  lib/features/home',
              prefixIcon: Icon(Icons.folder_special_outlined),
              helperText: 'Single files go here. Folder/ZIP already have paths.',
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cardDark,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Column(
              children: [
                Icon(Icons.cloud_upload_outlined,
                    size: 48, color: AppColors.accent.withValues(alpha: 0.9)),
                const SizedBox(height: 12),
                Text(
                  _sourceName ?? 'Nothing selected',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  _files.isEmpty
                      ? 'ZIP keeps structure · Folder keeps structure · Files use target path'
                      : '${preview.length} files ready',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _pickZip,
                        icon: const Icon(Icons.folder_zip_outlined, size: 18),
                        label: const Text('ZIP'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _pickFiles,
                        icon: const Icon(Icons.insert_drive_file_outlined,
                            size: 18),
                        label: const Text('Files'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy ? null : _pickFolder,
                        icon: const Icon(Icons.folder_open, size: 18),
                        label: const Text('Folder'),
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Strip ZIP root folder',
                      style: TextStyle(fontSize: 14)),
                  value: _stripRoot,
                  activeColor: AppColors.primary,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() {
                            _stripRoot = v;
                          }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _msgCtrl,
            enabled: !_busy,
            decoration: const InputDecoration(
              labelText: 'Commit message',
              prefixIcon: Icon(Icons.commit),
            ),
          ),
          const SizedBox(height: 16),
          if (_busy) ...[
            LinearProgressIndicator(
              value: _progressValue,
              backgroundColor: AppColors.borderDark,
              color: AppColors.primary,
            ),
            const SizedBox(height: 8),
            Text(_progress,
                style:
                    const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 12),
          ],
          ElevatedButton.icon(
            onPressed: _busy || _files.isEmpty || target == null ? null : _push,
            icon: const Icon(Icons.cloud_upload),
            label: Text(_busy ? 'Pushing…' : 'Commit & Push'),
          ),
          if (preview.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('Paths in commit',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            ...preview.take(80).map(
                  (f) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      f.path,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ),
                ),
            if (preview.length > 80)
              Text('+ ${preview.length - 80} more…',
                  style: const TextStyle(color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }
}
