import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:scifilens/core/material.dart';
import 'package:scifilens/core/theme/app_theme.dart';
import 'package:scifilens/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  testWidgets('bottom navigation opens the movie and science libraries', (
    tester,
  ) async {
    final testTheme = AppTheme.dark.copyWith(
      splashFactory: NoSplash.splashFactory,
    );
    await tester.pumpWidget(SciFiLensApp(theme: testTheme));
    await tester.pumpAndSettle();
    expect(find.text('Wonder what’s\nreally possible?'), findsOneWidget);

    await tester.tap(find.text('Movies').last);
    await tester.pumpAndSettle();
    expect(find.text('Stories, decoded.'), findsOneWidget);

    await tester.tap(find.text('Science').last);
    await tester.pumpAndSettle();
    expect(find.text('Real science, made clear.'), findsOneWidget);
  });
}
