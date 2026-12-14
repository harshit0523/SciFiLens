import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:scifilens/core/material.dart';
import 'package:scifilens/core/theme/app_theme.dart';
import 'package:scifilens/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  testWidgets('home discovery cards adapt and scroll at narrow scaled sizes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(
      SciFiLensApp(
        theme: AppTheme.dark.copyWith(splashFactory: NoSplash.splashFactory),
      ),
    );
    await tester.pumpAndSettle();

    final carousel = find.byKey(const Key('home-discovery-carousel'));
    await tester.scrollUntilVisible(carousel, 300);
    await tester.pumpAndSettle();
    expect(carousel, findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.drag(carousel, const Offset(-300, 0));
    await tester.pumpAndSettle();

    final carouselRect = tester.getRect(carousel);
    final labCardRect = tester.getRect(find.text('Hands-on lab'));
    expect(labCardRect.left, lessThan(carouselRect.right));
    expect(labCardRect.right, greaterThan(carouselRect.left));
    expect(tester.takeException(), isNull);
  });

  testWidgets('all primary destinations fit a narrow screen with larger text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(
      SciFiLensApp(
        theme: AppTheme.dark.copyWith(splashFactory: NoSplash.splashFactory),
      ),
    );
    await tester.pumpAndSettle();

    for (var index = 0; index < 5; index++) {
      await tester.tap(find.byType(NavigationDestination).at(index));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await tester.tap(find.byType(NavigationDestination).at(3));
    await tester.pumpAndSettle();
    expect(find.text('Explore the unknown'), findsOneWidget);

    await tester.tap(find.byTooltip('Profile and settings'));
    await tester.pumpAndSettle();
    expect(find.text('Your profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
