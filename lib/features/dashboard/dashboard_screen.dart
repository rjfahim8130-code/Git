import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/account_providers.dart';
import '../../core/providers/session_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../accounts/accounts_screen.dart';
import '../settings/settings_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});
  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  Map<String, dynamic>? _rate;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final api = ref.read(apiProvider);
    if (api == null) return;
    setState(() => _loading = true);
    try {
      final rl = await api.getRateLimit();
      if (mounted) setState(() { _rate = rl; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(activeAccountProvider);
    final session = ref.watch(sessionProvider);
    final hour = DateTime.now().hour;
    final greet = hour < 12 ? 'Good morning' : hour < 18 ? 'Good afternoon' : 'Good evening';

    return Scaffold(
      appBar: AppBar(title: const Text('Gito'), actions: [
        IconButton(icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
      ]),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text('$greet${account?.login != null ? ', ${account!.login}' : ''}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(account == null ? 'No account selected' : account.label,
            style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 20),

          if (account == null)
            EmptyState(icon: Icons.person_add_alt_1, title: 'Add a GitHub account',
              subtitle: 'Paste a Personal Access Token to get started.',
              action: ElevatedButton(onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AccountsScreen())), child: const Text('Manage Accounts')))
          else ...[
            _Card(title: 'Active Session', child: session == null
              ? const Text('No repository selected. Open Repos tab.', style: TextStyle(color: AppColors.textSecondary))
              : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(session.fullName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text('Branch: ${session.branch}', style: const TextStyle(color: AppColors.textSecondary)),
                ])),
            const SizedBox(height: 12),
            _Card(title: 'API Rate Limit', child: _loading
              ? const LinearProgressIndicator()
              : _rate == null
                ? const Text('Pull to refresh', style: TextStyle(color: AppColors.textSecondary))
                : Builder(builder: (_) {
                    final core = (_rate!['resources'] as Map?)?['core'] as Map?;
                    final rem = (core?['remaining'] as num?)?.toInt() ?? 0;
                    final lim = (core?['limit'] as num?)?.toInt() ?? 5000;
                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('$rem / $lim remaining', style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: lim == 0 ? 0 : rem / lim,
                        backgroundColor: AppColors.borderDark, color: rem < 100 ? AppColors.danger : AppColors.primary),
                    ]);
                  })),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AccountsScreen())),
              icon: const Icon(Icons.people_outline), label: const Text('Manage Accounts')),
          ],
        ]),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title; final Widget child;
  const _Card({required this.title, required this.child});
  @override
  Widget build(BuildContext context) {
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textSecondary)),
        const SizedBox(height: 10), child,
      ],
    )));
  }
}
