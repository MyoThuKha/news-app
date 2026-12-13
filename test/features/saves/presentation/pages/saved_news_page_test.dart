import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:news/features/saves/presentation/bloc/saved_news/saved_news_bloc.dart';
import 'package:news/features/saves/presentation/pages/saved_news_page.dart';
import 'package:news/features/saves/domain/entities/saved_news_entity.dart';
import '../../../../helpers/mock_data_factory.dart';
import 'saved_news_page_test.mocks.dart';

@GenerateMocks([SavedNewsBloc])
void main() {
  group('SavedNewsPage Widget Tests', () {
    late MockSavedNewsBloc mockSavedNewsBloc;

    setUp(() {
      mockSavedNewsBloc = MockSavedNewsBloc();
    });

    testWidgets('displays app bar with "Saved News" title', (tester) async {
      when(mockSavedNewsBloc.state).thenReturn(
        const SavedNewsState.initial(),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      expect(find.text('Saved News'), findsOneWidget);
    });

    testWidgets('displays loading indicator when data is loading',
        (tester) async {
      when(mockSavedNewsBloc.state).thenReturn(
        const SavedNewsState.loading(),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays saved news list when data is loaded',
        (tester) async {
      final savedNewsList = MockSavedNewsFactory.createMockSavedNewsList(
        count: 3,
      );

      when(mockSavedNewsBloc.state).thenReturn(
        SavedNewsState.success(news: savedNewsList),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      // Verify that saved news titles are displayed
      for (final savedNews in savedNewsList) {
        expect(find.text(savedNews.news.title), findsWidgets);
      }
    });

    testWidgets('displays "No Saved News yet" when list is empty',
        (tester) async {
      when(mockSavedNewsBloc.state).thenReturn(
        const SavedNewsState.success(news: []),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      expect(find.text('No Saved News yet.'), findsOneWidget);
    });

    testWidgets('displays error message when loading fails', (tester) async {
      const errorMessage = 'Failed to load saved news';
      when(mockSavedNewsBloc.state).thenReturn(
        const SavedNewsState.error(message: errorMessage),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      expect(find.text('Error: $errorMessage'), findsOneWidget);
    });

    testWidgets('displays correct number of saved news items',
        (tester) async {
      final savedNewsList = MockSavedNewsFactory.createMockSavedNewsList(
        count: 5,
      );

      when(mockSavedNewsBloc.state).thenReturn(
        SavedNewsState.success(news: savedNewsList),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      // Verify that all titles are displayed
      for (int i = 0; i < savedNewsList.length; i++) {
        expect(find.text(savedNewsList[i].news.title), findsWidgets);
      }
    });

    testWidgets('displays saved news descriptions', (tester) async {
      final savedNews = MockSavedNewsFactory.createMockSavedNews();

      when(mockSavedNewsBloc.state).thenReturn(
        SavedNewsState.success(news: [savedNews]),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      expect(find.text(savedNews.news.description), findsWidgets);
    });

    testWidgets('displays source name for each saved news item',
        (tester) async {
      final savedNews = MockSavedNewsFactory.createMockSavedNews(
        news: MockNewsFactory.createMockNews(
          name: 'BBC News',
        ),
      );

      when(mockSavedNewsBloc.state).thenReturn(
        SavedNewsState.success(news: [savedNews]),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      expect(find.text('BBC News'), findsWidgets);
    });

    testWidgets('list has proper spacing between items', (tester) async {
      final savedNewsList = MockSavedNewsFactory.createMockSavedNewsList(
        count: 3,
      );

      when(mockSavedNewsBloc.state).thenReturn(
        SavedNewsState.success(news: savedNewsList),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      // Verify SliverList.separated is used (which creates separators)
      expect(find.byType(SliverList), findsWidgets);
    });

    testWidgets('page structure includes CustomScrollView', (tester) async {
      when(mockSavedNewsBloc.state).thenReturn(
        const SavedNewsState.initial(),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      expect(find.byType(CustomScrollView), findsOneWidget);
    });

    testWidgets('has SliverAppBar in the page structure', (tester) async {
      when(mockSavedNewsBloc.state).thenReturn(
        const SavedNewsState.initial(),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      expect(find.byType(SliverAppBar), findsOneWidget);
    });

    testWidgets('displays multiple saved news with different titles',
        (tester) async {
      final savedNewsList = [
        MockSavedNewsFactory.createMockSavedNews(
          news: MockNewsFactory.createMockNews(
            title: 'First Saved Article',
          ),
        ),
        MockSavedNewsFactory.createMockSavedNews(
          news: MockNewsFactory.createMockNews(
            title: 'Second Saved Article',
          ),
        ),
        MockSavedNewsFactory.createMockSavedNews(
          news: MockNewsFactory.createMockNews(
            title: 'Third Saved Article',
          ),
        ),
      ];

      when(mockSavedNewsBloc.state).thenReturn(
        SavedNewsState.success(news: savedNewsList),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      expect(find.text('First Saved Article'), findsWidgets);
      expect(find.text('Second Saved Article'), findsWidgets);
      expect(find.text('Third Saved Article'), findsWidgets);
    });

    testWidgets('has Scaffold structure for the page', (tester) async {
      when(mockSavedNewsBloc.state).thenReturn(
        const SavedNewsState.initial(),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      expect(find.byType(Scaffold), findsOneWidget);
    });

    testWidgets('successful state builds correct widget tree',
        (tester) async {
      final savedNewsList = MockSavedNewsFactory.createMockSavedNewsList(
        count: 2,
      );

      when(mockSavedNewsBloc.state).thenReturn(
        SavedNewsState.success(news: savedNewsList),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      // Verify basic structure
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(CustomScrollView), findsOneWidget);
      expect(find.byType(SliverAppBar), findsOneWidget);
      expect(find.byType(SliverList), findsWidgets);
    });

    testWidgets('handles state transitions correctly', (tester) async {
      when(mockSavedNewsBloc.state).thenReturn(
        const SavedNewsState.loading(),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Update state to success
      final savedNewsList = MockSavedNewsFactory.createMockSavedNewsList(
        count: 2,
      );
      when(mockSavedNewsBloc.state).thenReturn(
        SavedNewsState.success(news: savedNewsList),
      );

      await tester.pumpWidget(
        BlocProvider<SavedNewsBloc>.value(
          value: mockSavedNewsBloc,
          child: MaterialApp(
            home: const SavedNewsPage(),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text(savedNewsList[0].news.title), findsWidgets);
    });
  });
}
