import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/localization/app_strings.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../core/sync/sync_coordinator.dart';
import '../features/repositories/repositories_screen.dart';
import '../features/upload/upload_screen.dart';
import '../features/explorer/explorer_screen.dart';
import '../features/actions/actions_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/git_tools/more_screen.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});
  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const DashboardScreen(),
      const RepositoriesScreen(),
      const UploadScreen(),
      const _ExploreShell(),
      const ActionsScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) { setState(() => _index = i); ref.read(syncCoordinatorProvider.notifier).syncNow(); },
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: context.strings.navHome),
          NavigationDestination(icon: const Icon(Icons.folder_outlined), selectedIcon: const Icon(Icons.folder), label: context.strings.navRepos),
          NavigationDestination(icon: const Icon(Icons.upload_outlined), selectedIcon: const Icon(Icons.upload), label: context.strings.navPush),
          NavigationDestination(icon: const Icon(Icons.explore_outlined), selectedIcon: const Icon(Icons.explore), label: context.strings.navExplore),
          NavigationDestination(icon: const Icon(Icons.play_circle_outline), selectedIcon: const Icon(Icons.play_circle), label: context.strings.navBuilds),
        ],
      ),
    );
  }
}

class _ExploreShell extends StatefulWidget {
  const _ExploreShell();
  @override
  State<_ExploreShell> createState() => _ExploreShellState();
}

class _ExploreShellState extends State<_ExploreShell> with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);
  @override
  void dispose() { _tabs.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.strings.navExplore),
        bottom: TabBar(controller: _tabs, tabs: const [
          Tab(text: context.strings.files), Tab(text: context.strings.more),
        ]),
        actions: [
          IconButton(icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()))),
        ],
      ),
      body: TabBarView(controller: _tabs, children: const [
        ExplorerScreen(), MoreScreen(),
      ]),
    );
  }
}
