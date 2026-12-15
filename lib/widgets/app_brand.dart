import '../core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.

import '../core/theme/app_theme.dart'; // Shared colors and styles so screens match the app theme.

class AppBrand extends StatelessWidget {
  const AppBrand({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        height: 32,
        width: 32,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: const LinearGradient(
            colors: [AppTheme.blue, AppTheme.cyan],
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.cyan.withValues(alpha: 0.25),
              blurRadius: 16,
            ),
          ],
        ),
        child: const Icon(
          Icons.auto_awesome,
          size: 19,
          color: AppTheme.background,
        ),
      ),
      const SizedBox(width: 9),
      const Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            'SciFiLens',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
        ),
      ),
    ],
  );
}
