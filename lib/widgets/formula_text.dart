import '../core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.
import 'package:flutter_math_fork/flutter_math.dart'; // Displays equations using LaTeX-style math notation.

/// Renders ordinary prose with delimited TeX and full equations as math.
class FormulaText extends StatelessWidget {
  const FormulaText({
    required this.text,
    this.isFormula = false,
    this.color = Colors.white70,
    this.fontSize = 15,
    super.key,
  });

  final String text;
  final bool isFormula;
  final Color color;
  final double fontSize;

  static final _delimited = RegExp(r'\$\$(.+?)\$\$|\$(.+?)\$', dotAll: true);

  @override
  Widget build(BuildContext context) {
    if (isFormula) return _equation(context, _normalize(text), fontSize + 2);
    final matches = _delimited.allMatches(text).toList(growable: false);
    if (matches.isEmpty) {
      return SelectableText(
        text,
        style: TextStyle(color: color, height: 1.55, fontSize: fontSize),
      );
    }

    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final match in matches) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      final tex = (match.group(1) ?? match.group(2) ?? '').trim();
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Math.tex(
            _normalize(tex),
            mathStyle: MathStyle.text,
            textStyle: TextStyle(color: color, fontSize: fontSize),
            onErrorFallback: (_) => Text(
              tex,
              style: TextStyle(color: color, fontSize: fontSize),
            ),
          ),
        ),
      );
      cursor = match.end;
    }
    if (cursor < text.length) spans.add(TextSpan(text: text.substring(cursor)));

    return SelectableText.rich(
      TextSpan(
        style: TextStyle(color: color, height: 1.55, fontSize: fontSize),
        children: spans,
      ),
    );
  }

  Widget _equation(BuildContext context, String tex, double size) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 8, bottom: 4),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.22),
      ),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Math.tex(
        tex,
        mathStyle: MathStyle.display,
        textStyle: TextStyle(color: color, fontSize: size),
        onErrorFallback: (_) => SelectableText(
          tex,
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontFamily: 'monospace',
          ),
        ),
      ),
    ),
  );

  static String _normalize(String value) {
    var result = value
        .trim()
        .replaceAll(RegExp(r'^\$\$?|\$\$?$'), '')
        .replaceAll(r'\(', '')
        .replaceAll(r'\)', '')
        .replaceAll(r'\[', '')
        .replaceAll(r'\]', '');
    result = result.replaceAll(
      RegExp(r'<br\s*/?>', caseSensitive: false),
      ' ',
    );
    result = result.replaceAllMapped(
      RegExp(r'<sub>(.*?)</sub>', caseSensitive: false),
      (match) => '_{${match.group(1)}}',
    );
    result = result.replaceAllMapped(
      RegExp(r'<sup>(.*?)</sup>', caseSensitive: false),
      (match) => '^{${match.group(1)}}',
    );
    result = result
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&times;', r'\times ')
        .replaceAll('&divide;', r'\div ')
        .replaceAll('&nbsp;', r'\,')
        .replaceAll('×', r'\times ')
        .replaceAll('÷', r'\div ')
        .replaceAll('π', r'\pi ')
        .replaceAll('∞', r'\infty ')
        .replaceAll('·', r'\cdot ')
        .replaceAll('−', '-');
    return result;
  }
}
