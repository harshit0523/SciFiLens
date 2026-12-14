import 'dart:async';

import 'core/material.dart';

import 'app.dart';
import 'core/theme/app_theme.dart';
import 'services/app_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    AppServices.theme.load(),
    AppServices.auth.restoreSession(),
  ]);
  runApp(const SciFiLensApp());
}

class SciFiLensApp extends StatefulWidget {
  const SciFiLensApp({super.key, this.theme});

  final ThemeData? theme;

  @override
  State<SciFiLensApp> createState() => _SciFiLensAppState();
}

class _SciFiLensAppState extends State<SciFiLensApp> {
  @override
  void initState() {
    super.initState();
    unawaited(AppServices.theme.load());
  }

  @override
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
