import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';

/// Shared HTML presentation for ticket replies and knowledge base articles.
class SupportHtml extends StatelessWidget {
  const SupportHtml.reply(this.body, {super.key}) : _article = false;
  const SupportHtml.article(this.body, {super.key}) : _article = true;

  final String body;
  final bool _article;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return HtmlWidget(
      body,
      textStyle: TextStyle(
        color: colors.onSurface,
        fontSize: _article ? 15 : 14,
        height: _article ? 1.6 : null,
      ),
      customStylesBuilder: (element) {
        final tag = element.localName;
        if (tag == 'a') {
          return {'color': _css(colors.primary), 'text-decoration': 'none'};
        }
        if (tag == 'p') {
          return {'margin': _article ? '0 0 12px' : '0 0 8px'};
        }
        if (!_article) return null;
        return switch (tag) {
          'h1' => _heading(22, 700, 16, 8),
          'h2' => _heading(19, 700, 14, 8),
          'h3' => _heading(17, 600, 12, 6),
          'code' => {
            'background-color': _css(colors.surfaceContainerHighest),
            'padding': '2px 4px',
            'font-family': 'monospace',
            'font-size': '13px',
          },
          'pre' => {
            'background-color': _css(colors.surfaceContainerHigh),
            'padding': '12px',
          },
          'blockquote' => {
            'border-left':
                '3px solid ${_css(colors.primary.withValues(alpha: 0.4))}',
            'padding-left': '12px',
            'margin': '8px 0',
          },
          'ul' || 'ol' => {'margin': '0 0 12px'},
          _ => null,
        };
      },
    );
  }

  static Map<String, String> _heading(
    int size,
    int weight,
    int top,
    int bottom,
  ) => {
    'font-size': '${size}px',
    'font-weight': '$weight',
    'margin': '${top}px 0 ${bottom}px',
  };

  static String _css(Color color) {
    final rgb = color.toARGB32();
    return 'rgba(${(rgb >> 16) & 255}, ${(rgb >> 8) & 255}, ${rgb & 255}, ${color.a})';
  }
}
