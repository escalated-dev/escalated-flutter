import 'package:escalated/escalated.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _ArticleApi implements ApiService {
  @override
  Future<Article> getArticle(String slug) async => Article.fromJson({
    'id': 7,
    'title': 'Account',
    'slug': slug,
    'body':
        '<h2>Reset access</h2><blockquote>Save your key</blockquote>'
        '<ol><li>Open <code>Settings</code></li></ol><pre>done</pre>',
    'created_at': '2026-01-01',
    'updated_at': '2026-01-01',
  });

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _app(Widget home) => ProviderScope(
  overrides: [apiServiceProvider.overrideWithValue(_ArticleApi())],
  child: MaterialApp(
    localizationsDelegates: const [AppLocalizations.delegate],
    home: home,
  ),
);

TextStyle? _style(WidgetTester tester, String text, int offset) {
  final rich = tester.widget<RichText>(find.text(text, findRichText: true));
  return rich.text.getSpanForPosition(TextPosition(offset: offset))?.style;
}

void main() {
  testWidgets('reply thread decodes entities and renders inline formatting', (
    tester,
  ) async {
    final reply = Reply.fromJson({
      'author': {'name': 'Ada'},
      'body':
          '<p>Hello &amp; <strong>welcome</strong></p>'
          '<p><a href="https://example.org/help">Guide</a></p>',
    });
    await tester.pumpWidget(
      _app(Scaffold(body: ReplyThread(replies: [reply]))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hello & welcome', findRichText: true), findsOneWidget);
    expect(_style(tester, 'Hello & welcome', 9)?.fontWeight, FontWeight.bold);
    expect(find.text('Guide', findRichText: true), findsOneWidget);
    expect(find.textContaining('<strong>', findRichText: true), findsNothing);
  });

  testWidgets('article screen displays headings, quotes, lists and code', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const KbArticleScreen(slug: 'account')));
    await tester.pumpAndSettle();
    expect(_style(tester, 'Reset access', 0)?.fontSize, 19);
    for (final text in ['Reset access', 'Save your key', 'Settings', 'done']) {
      expect(find.textContaining(text, findRichText: true), findsOneWidget);
    }
  });
}
