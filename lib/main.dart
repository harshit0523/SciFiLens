import 'core/material.dart';

import 'app.dart';
import 'core/theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SciFiLensApp());
}

class SciFiLensApp extends StatelessWidget {
  const SciFiLensApp({super.key, this.theme});

  final ThemeData? theme;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SciFiLens',
    debugShowCheckedModeBanner: false,
    theme: theme ?? AppTheme.dark,
    home: const AppShell(),
  );
}
