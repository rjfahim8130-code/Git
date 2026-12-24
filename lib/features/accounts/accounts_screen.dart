import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/github/github_api.dart';
import '../../core/providers/account_providers.dart';
import '../../core/storage/account_store.dart';
import '../../core/theme/app_colors.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    final activeId = ref.watch(activeAccountIdProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Accounts')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _add(context, ref), child: const Icon(Icons.add)),
      body: accounts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (list.isEmpty) return const Center(child: Text('No accounts yet'));
          return ListView.separated(
            itemCount: list.length, separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final a = list[i];
              final isActive = a.id == activeId || (activeId == null && i == 0);
              return ListTile(
                leading: CircleAvatar(backgroundImage: a.avatarUrl != null ? NetworkImage(a.avatarUrl!) : null,
                  child: a.avatarUrl == null ? Text(a.label[0].toUpperCase()) : null),
                title: Text(a.label),
                subtitle: Text(a.login ?? 'Not validated'),
                trailing: isActive
                  ? const Chip(label: Text('Active', style: TextStyle(fontSize: 11)),
                      backgroundColor: AppColors.primary, labelStyle: TextStyle(color: Colors.white))
                  : TextButton(onPressed: () => ref.read(activeAccountIdProvider.notifier).set(a.id), child: const Text('Use')),
                onLongPress: () async {
                  final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
                    title: const Text('Remove account?'), content: Text(a.label),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                        onPressed: () => Navigator.pop(c, true), child: const Text('Remove')),
                    ],
                  ));
                  if (ok == true) await ref.read(accountsProvider.notifier).remove(a.id);
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final labelCtrl = TextEditingController();
    final tokenCtrl = TextEditingController();
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: const Text('Add Account'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: labelCtrl, decoration: const InputDecoration(labelText: 'Label')),
        const SizedBox(height: 12),
        TextField(controller: tokenCtrl, decoration: const InputDecoration(labelText: 'Personal Access Token'),
          obscureText: true, maxLines: 2),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
        ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Add')),
      ],
    ));
    if (ok != true) return;
    final token = tokenCtrl.text.trim();
    if (token.isEmpty) return;
    String? login; String? avatar;
    try {
      final api = GitHubApi(token);
      final user = await api.getUser();
      login = user['login'] as String?;
      avatar = user['avatar_url'] as String?;
    } catch (_) {}
    final account = GhAccount(
      id: const Uuid().v4(), label: labelCtrl.text.trim().isEmpty ? (login ?? 'Account') : labelCtrl.text.trim(),
      token: token, login: login, avatarUrl: avatar,
    );
    await ref.read(accountsProvider.notifier).upsert(account);
    await ref.read(activeAccountIdProvider.notifier).set(account.id);
  }
}
