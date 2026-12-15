import '../core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.
import '../core/theme/app_theme.dart'; // Shared colors and styles so screens match the app theme.
import 'formula_text.dart'; // Renders scientific equations as formatted math.

class DetailSheet extends StatelessWidget {
  const DetailSheet({
    required this.title,
    required this.eyebrow,
    required this.sections,
    this.accent = AppTheme.cyan,
    this.trailing,
    this.afterSections,
    super.key,
  });

  final String title;
  final String eyebrow;
  final List<(String, String)> sections;
  final Color accent;
  final Widget? trailing;
  final Widget? afterSections;

  static Future<void> show(
    BuildContext context, {
    required String title,
    required String eyebrow,
    required List<(String, String)> sections,
    Color accent = AppTheme.cyan,
    Widget? trailing,
    Widget? afterSections,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surface,
    builder: (_) => DetailSheet(
      title: title,
      eyebrow: eyebrow,
      sections: sections,
      accent: accent,
      trailing: trailing,
      afterSections: afterSections,
    ),
  );

  bool _isFormulaSection(String heading) {
    final value = heading.toLowerCase();
    return value.contains('formula') ||
        value.contains('equation') ||
        value.contains('calculated outputs');
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      maxChildSize: 0.95,
      minChildSize: 0.45,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            eyebrow.toUpperCase(),
            style: TextStyle(
              color: accent,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 9),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          if (trailing != null) ...[const SizedBox(height: 12), trailing!],
          const SizedBox(height: 16),
          for (final section in sections)
            Padding(
              padding: const EdgeInsets.only(bottom: 17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.$1,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 5),
                  FormulaText(
                    text: section.$2,
                    isFormula: _isFormulaSection(section.$1),
                  ),
                ],
              ),
            ),
          ?afterSections,
        ],
      ),
    ),
  );
}
