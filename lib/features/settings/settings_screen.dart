import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/storage/db/app_database.dart';
import '../../core/theme/app_colors.dart';
import '../accounts/accounts_screen.dart';
import 'downloads_history_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});
  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  Map<String, int>? _counts;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    try {
      final c = await AppDatabase.instance.tableRowCounts();
      if (mounted) setState(() => _counts = c);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeModeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(children: [
        const ListTile(title: Text('APPEARANCE', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w700))),
        ListTile(
          title: const Text('Theme'),
          subtitle: Text(theme.name),
          trailing: SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.system, label: Text('Sys')),
            ],
            selected: {theme},
            onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).set(s.first),
          ),
        ),
        const Divider(),
        const ListTile(title: Text('ACCOUNTS', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w700))),
        ListTile(leading: const Icon(Icons.people_outline), title: const Text('Manage Accounts'),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountsScreen()))),
        const Divider(),
        const ListTile(title: Text('STORAGE', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w700))),
        if (_counts != null)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(_counts!.entries.map((e) => '${e.key}: ${e.value}').join(' · '),
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
        ListTile(leading: const Icon(Icons.download_outlined), title: const Text('Downloads History'),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DownloadsHistoryScreen()))),
        ListTile(leading: const Icon(Icons.cleaning_services_outlined), title: const Text('Clear Cache'),
          onTap: () async {
            await AppDatabase.instance.clearCacheTables();
            await _loadCounts();
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cache cleared')));
          }),
        ListTile(leading: const Icon(Icons.delete_forever, color: AppColors.danger), title: const Text('Reset Database'),
          onTap: () async {
            final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
              title: const Text('Reset Database?'), content: const Text('All local cache and history will be deleted. Tokens stay safe.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                  onPressed: () => Navigator.pop(c, true), child: const Text('Reset')),
              ],
            ));
            if (ok == true) { await AppDatabase.instance.reset(); await _loadCounts(); }
          }),
        const Divider(),
        const ListTile(title: Text('ABOUT', style: TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w700))),
        const ListTile(title: Text('Gito'), subtitle: Text('v2.0.0 — No backend. Direct GitHub API.')),
      ]),
    );
  }
}
