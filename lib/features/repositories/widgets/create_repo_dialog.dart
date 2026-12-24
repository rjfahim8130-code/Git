import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/github/github_api_ext.dart';
import '../../../core/providers/account_providers.dart';

class CreateRepoDialog {
  static Future<bool> show(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var private = true;
    final ok = await showDialog<bool>(context: context, builder: (c) => StatefulBuilder(
      builder: (c, setS) => AlertDialog(
        title: const Text('Create Repository'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
          const SizedBox(height: 10),
          TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description (optional)')),
          SwitchListTile(title: const Text('Private'), value: private, onChanged: (v) => setS(() => private = v)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(c, true), child: const Text('Create')),
        ],
      ),
    ));
    if (ok != true || nameCtrl.text.trim().isEmpty) return false;
    final api = ref.read(apiProvider);
    if (api == null) return false;
    try {
      await api.createRepo(name: nameCtrl.text.trim(), description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(), private: private);
      return true;
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      return false;
    }
  }
}
