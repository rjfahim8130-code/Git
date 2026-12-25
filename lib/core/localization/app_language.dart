import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported UI languages. The app defaults to the device language when it is
/// Bengali or English; otherwise it uses English.
enum AppLanguage { system, bengali, english }

final appLanguageProvider =
    StateNotifierProvider<AppLanguageController, AppLanguage>(
  (ref) => AppLanguageController()..load(),
);

class AppLanguageController extends StateNotifier<AppLanguage> {
  AppLanguageController() : super(AppLanguage.system);

  static const _key = 'app_language_v1';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    state = AppLanguage.values.firstWhere(
      (value) => value.name == raw,
      orElse: () => AppLanguage.system,
    );
  }

  Future<void> setLanguage(AppLanguage value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, value.name);
  }

  Locale resolve(Locale deviceLocale) {
    switch (state) {
      case AppLanguage.bengali:
        return const Locale('bn');
      case AppLanguage.english:
        return const Locale('en');
      case AppLanguage.system:
        return deviceLocale.languageCode == 'bn'
            ? const Locale('bn')
            : const Locale('en');
    }
  }
}
