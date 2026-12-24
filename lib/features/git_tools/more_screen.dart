import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/session_provider.dart';
import '../../core/widgets/empty_state.dart';
import '../commits/commits_screen.dart';
import 'pr/pull_requests_screen.dart';
import 'issues/issues_screen.dart';
import 'tags/tags_screen.dart';
import 'releases/releases_screen.dart';
import 'compare/compare_screen.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session == null) return const EmptyState(icon: Icons.extension_outlined, title: 'No active repo');
    return ListView(children: [
      _tile(context, Icons.history, 'Commits', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CommitsScreen()))),
      _tile(context, Icons.merge_type, 'Pull Requests', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PullRequestsScreen()))),
      _tile(context, Icons.bug_report_outlined, 'Issues', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const IssuesScreen()))),
      _tile(context, Icons.local_offer_outlined, 'Tags', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TagsScreen()))),
      _tile(context, Icons.new_releases_outlined, 'Releases', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReleasesScreen()))),
      _tile(context, Icons.compare_arrows, 'Compare', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CompareScreen()))),
    ]);
  }

  Widget _tile(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return ListTile(leading: Icon(icon), title: Text(title), trailing: const Icon(Icons.chevron_right), onTap: onTap);
  }
}
