import 'package:flutter_test/flutter_test.dart';
import 'package:gito/core/localization/app_strings.dart';
import 'package:flutter/widgets.dart';

void main() {
  group('AppStrings', () {
    test('provides Bengali labels for Bengali locale', () {
      const strings = AppStrings(Locale('bn'));
      expect(strings.settings, 'সেটিংস');
      expect(strings.helpCenter, 'সহায়তা কেন্দ্র');
      expect(strings.noBackend, contains('GitHub API'));
    });

    test('provides English labels for English locale', () {
      const strings = AppStrings(Locale('en'));
      expect(strings.settings, 'Settings');
      expect(strings.helpCenter, 'Help Center');
      expect(strings.noBackend, contains('Direct GitHub API'));
    });
  });
}
