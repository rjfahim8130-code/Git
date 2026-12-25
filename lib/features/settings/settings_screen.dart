import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/app_strings.dart';
import '../../core/storage/db/app_database.dart';
import '../../core/theme/app_colors.dart';
import '../accounts/accounts_screen.dart';
import '../help/help_center_screen.dart';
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

  Future<void> _clearCache() async {
    await AppDatabase.instance.clearCacheTables();
    await _loadCounts();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.strings.cacheCleared)),
      );
    }
  }

  Future<void> _resetDatabase() async {
    final s = context.strings;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(s.resetQuestion),
        content: Text(s.resetWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            onPressed: () => Navigator.pop(c, true),
            child: Text(s.reset),
          ),
        ],
      ),
    );
    if (ok == true) {
      await AppDatabase.instance.reset();
      await _loadCounts();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final theme = ref.watch(themeModeProvider);
    final language = ref.watch(appLanguageProvider);

    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: ListView(
        children: [
          _section(s.appearance.toUpperCase()),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(s.theme),
            subtitle: Text(theme.name),
            trailing: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.dark, label: Text(s.dark)),
                ButtonSegment(value: ThemeMode.light, label: Text(s.light)),
                ButtonSegment(value: ThemeMode.system, label: Text(s.system)),
              ],
              selected: {theme},
              onSelectionChanged: (selection) =>
                  ref.read(themeModeProvider.notifier).set(selection.first),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.translate),
            title: Text(s.language),
            subtitle: Text(_languageName(language, s)),
            trailing: DropdownButton<AppLanguage>(
              value: language,
              items: [
                DropdownMenuItem(
                  value: AppLanguage.system,
                  child: Text(s.systemDefault),
                ),
                DropdownMenuItem(
                  value: AppLanguage.bengali,
                  child: Text(s.bengali),
                ),
                DropdownMenuItem(
                  value: AppLanguage.english,
                  child: Text(s.english),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  ref.read(appLanguageProvider.notifier).setLanguage(value);
                }
              },
            ),
          ),
          const Divider(),
          _section(s.accounts.toUpperCase()),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: Text(s.manageAccounts),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AccountsScreen()),
            ),
          ),
          const Divider(),
          _section(s.storage.toUpperCase()),
          if (_counts != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                _counts!.entries.map((e) => '${e.key}: ${e.value}').join(' · '),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ListTile(
            leading: const Icon(Icons.download_outlined),
            title: Text(s.downloads),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const DownloadsHistoryScreen(),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.cleaning_services_outlined),
            title: Text(s.clearCache),
            onTap: _clearCache,
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: AppColors.danger),
            title: Text(s.resetDatabase),
            onTap: _resetDatabase,
          ),
          const Divider(),
          _section(s.helpCenter.toUpperCase()),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: Text(s.helpCenter),
            subtitle: Text(s.helpSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HelpCenterScreen()),
            ),
          ),
          const Divider(),
          _section(s.about.toUpperCase()),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('Gito'),
            subtitle: Text('v2.1.0 · ${s.noBackend}'),
          ),
        ],
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 0.8,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w800,
          ),
        ),
      );

  String _languageName(AppLanguage value, AppStrings s) {
    switch (value) {
      case AppLanguage.system:
        return s.systemDefault;
      case AppLanguage.bengali:
        return s.bengali;
      case AppLanguage.english:
        return s.english;
    }
  }
}
