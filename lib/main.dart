// App entry point: initializes Flutter and restores saved app settings and login.
import 'dart:async'; // Dart asynchronous tools such as Future, Timer, and unawaited work.

import 'core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.

import 'app.dart'; // Root widget and app-wide navigation shell.
import 'core/theme/app_theme.dart'; // Shared colors and styles so screens match the app theme.
import 'services/app_services.dart'; // Shared app services such as account, content, and preferences.
// Dart/Flutter syntax guide for this project:
// - `import` makes code from the Dart SDK, Flutter packages, or another project file available here.
// - `class` defines a reusable type; `extends` inherits behavior, and `implements` promises an interface.
// - `final` means assign once at runtime; `const` means a compile-time constant.
// - `Future<T>` represents a result that arrives later; `async` and `await` make that work readable.
// - A leading `_` marks a name private to its Dart library (usually this file).
// - `@override` marks a method supplied by a parent class; `build` returns the widgets Flutter draws.
// - `setState` tells Flutter that local screen data changed and the affected UI should be rebuilt.

// `async` lets startup wait for device storage before showing the first screen.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    AppServices.theme.load(),
    AppServices.auth.restoreSession(),
  ]);
  runApp(const SciFiLensApp());
}

// A StatefulWidget can rebuild when app-wide state, such as the selected theme, changes.
class SciFiLensApp extends StatefulWidget {
  const SciFiLensApp({super.key, this.theme});

  final ThemeData? theme;

  @override
  State<SciFiLensApp> createState() => _SciFiLensAppState();
}

class _SciFiLensAppState extends State<SciFiLensApp> {
  @override
  // initState runs once when this widget enters the screen tree.
  void initState() {
    super.initState();
    unawaited(AppServices.theme.load());
  }

  @override
  // build describes the UI; AnimatedBuilder redraws it when the theme notifier changes.
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppServices.theme,
    builder: (context, _) => MaterialApp(
      title: 'SciFiLens',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: widget.theme ?? AppTheme.dark,
      themeMode: widget.theme == null ? AppServices.theme.mode : ThemeMode.dark,
      home: const AppShell(),
    ),
  );
}
