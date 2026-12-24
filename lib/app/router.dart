import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_colors.dart';
import '../features/dashboard/dashboard_screen.dart';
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
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.folder_outlined), selectedIcon: Icon(Icons.folder), label: 'Repos'),
          NavigationDestination(icon: Icon(Icons.upload_outlined), selectedIcon: Icon(Icons.upload), label: 'Push'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.play_circle_outline), selectedIcon: Icon(Icons.play_circle), label: 'Builds'),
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
        title: const Text('Explore'),
        bottom: TabBar(controller: _tabs, tabs: const [
          Tab(text: 'Files'), Tab(text: 'More'),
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
