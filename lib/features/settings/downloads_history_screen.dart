import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_filex/open_filex.dart';
import '../../core/storage/db/app_database.dart';
import '../../core/storage/db/dao/downloads_dao.dart';
import '../../core/theme/app_colors.dart';

class DownloadsHistoryScreen extends ConsumerStatefulWidget {
  const DownloadsHistoryScreen({super.key});
  @override
  ConsumerState<DownloadsHistoryScreen> createState() => _DownloadsHistoryScreenState();
}

class _DownloadsHistoryScreenState extends ConsumerState<DownloadsHistoryScreen> {
  List<Map<String, Object?>> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final dao = DownloadsDao(AppDatabase.instance);
    final rows = await dao.list();
    if (mounted) setState(() { _items = rows; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _items.isEmpty
          ? const Center(child: Text('No downloads yet', style: TextStyle(color: AppColors.textSecondary)))
          : ListView.separated(
              itemCount: _items.length, separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final r = _items[i];
                final name = r['artifact_name'] as String? ?? 'file';
                final path = r['file_path'] as String?;
                final repo = r['repo_full_name'] as String? ?? '';
                return ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(name), subtitle: Text(repo),
                  onTap: path == null ? null : () => OpenFilex.open(path),
                );
              },
            ),
    );
  }
}
