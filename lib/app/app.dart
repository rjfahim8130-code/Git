import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers/theme_provider.dart';
import '../core/localization/app_language.dart';
import '../core/localization/app_strings.dart';
import '../core/sync/sync_coordinator.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

class GitoApp extends ConsumerStatefulWidget {
  const GitoApp({super.key});
  @override
  ConsumerState<GitoApp> createState() => _GitoAppState();
}

class _GitoAppState extends ConsumerState<GitoApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(syncCoordinatorProvider.notifier).syncNow(force: true);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(syncCoordinatorProvider.notifier).syncNow();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    // Watch language so MaterialApp rebuilds when user changes it.
    ref.watch(appLanguageProvider);
    final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
    final locale = ref.read(appLanguageProvider.notifier).resolve(deviceLocale);

    return MaterialApp(
      title: 'Gito',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('bn')],
      localizationsDelegates: const [
        AppStringsDelegate(),
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
      ],
      home: const HomeShell(),
    );
  }
}
