import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gito/app/app.dart';

void main() {
  testWidgets('GitoApp builds', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: GitoApp(),
      ),
    );
    // Allow first frame; bootstrap/DB may not be fully ready in unit test.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(GitoApp), findsOneWidget);
  });
}
