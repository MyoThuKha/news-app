import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news/core/utils/date_format_util.dart';
import 'package:news/features/news/domain/entities/entities.dart';
import 'package:news/features/news/presentation/widgets/news_tile.dart';

void main() {
  group('NewsTile Widget Tests', () {
    late NewsEntity testNewsEntity;

    setUp(() {
      testNewsEntity = NewsEntity(
        source: SourceEntity(id: 'test-source', name: 'Test Source'),
        author: 'Test Author',
        title: 'Test News Title',
        description: 'Test news description for widget testing',
        url: 'https://example.com/news/1',
        urlToImage: 'https://example.com/image.jpg',
        publishedAt: DateFormatUtil.parseUtc('2024-01-01T00:00:00Z'),
        content: 'Test news content',
      );
    });

    testWidgets('should display news tile with title and description', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NewsTile(newsData: testNewsEntity)),
        ),
      );

      expect(find.byType(ListTile), findsOneWidget);
      expect(find.text('Test News Title'), findsOneWidget);
      expect(
        find.text('Test news description for widget testing'),
        findsOneWidget,
      );
    });

    testWidgets('should find title using text finder', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NewsTile(newsData: testNewsEntity)),
        ),
      );

      final titleFinder = find.text('Test News Title');
      expect(titleFinder, findsOneWidget);

      final titleWidget = tester.widget<Text>(titleFinder);
      expect(titleWidget.data, equals('Test News Title'));
    });

    testWidgets('should find description using text finder', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NewsTile(newsData: testNewsEntity)),
        ),
      );

      final descriptionFinder = find.text(
        'Test news description for widget testing',
      );
      expect(descriptionFinder, findsOneWidget);

      final descriptionWidget = tester.widget<Text>(descriptionFinder);
      expect(
        descriptionWidget.data,
        equals('Test news description for widget testing'),
      );
    });

    testWidgets('should find NewsTile using widget type finder', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NewsTile(newsData: testNewsEntity)),
        ),
      );

      final newsTileFinder = find.byType(NewsTile);
      expect(newsTileFinder, findsOneWidget);
    });

    testWidgets('should find ListTile using widget type finder', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NewsTile(newsData: testNewsEntity)),
        ),
      );

      final listTileFinder = find.byType(ListTile);
      expect(listTileFinder, findsOneWidget);
    });

    testWidgets('should find Text widgets using widget type finder', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NewsTile(newsData: testNewsEntity)),
        ),
      );

      final textWidgetsFinder = find.byType(Text);
      expect(textWidgetsFinder, findsNWidgets(2));
    });

    testWidgets('should find widget by key if key is provided', (tester) async {
      const testKey = Key('news-tile-key');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: NewsTile(key: testKey, newsData: testNewsEntity),
          ),
        ),
      );

      final keyFinder = find.byKey(testKey);
      expect(keyFinder, findsOneWidget);
    });

    testWidgets('should verify tile layout structure', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NewsTile(newsData: testNewsEntity)),
        ),
      );

      final listTileFinder = find.byType(ListTile);
      final listTileWidget = tester.widget<ListTile>(listTileFinder);

      expect(listTileWidget.title, isA<Text>());
      expect(listTileWidget.subtitle, isA<Text>());

      final titleText = listTileWidget.title as Text;
      final subtitleText = listTileWidget.subtitle as Text;

      expect(titleText.data, equals('Test News Title'));
      expect(
        subtitleText.data,
        equals('Test news description for widget testing'),
      );
    });

    testWidgets('should handle empty title and description gracefully', (
      tester,
    ) async {
      final emptyNewsEntity = const NewsEntity(
        source: SourceEntity(id: '', name: ''),
        author: '',
        title: '',
        description: '',
        url: '',
        urlToImage: '',
        publishedAt: null,
        content: '',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NewsTile(newsData: emptyNewsEntity)),
        ),
      );

      expect(find.byType(ListTile), findsOneWidget);
      expect(find.byType(Text), findsNWidgets(2));
      expect(find.text(''), findsNWidgets(2));
    });

    testWidgets('should find descendants using find.descendant', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NewsTile(newsData: testNewsEntity)),
        ),
      );

      final newsTileFinder = find.byType(NewsTile);
      final titleDescendant = find.descendant(
        of: newsTileFinder,
        matching: find.text('Test News Title'),
      );

      expect(titleDescendant, findsOneWidget);
    });

    testWidgets('should verify widget exists using widget predicate', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: NewsTile(newsData: testNewsEntity)),
        ),
      );

      final textWithTitle = find.byWidgetPredicate((widget) {
        return widget is Text && widget.data == 'Test News Title';
      });

      expect(textWithTitle, findsOneWidget);
    });
  });
}
