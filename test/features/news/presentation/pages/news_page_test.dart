import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:news/config/themes/app_theme_mode.dart';
import 'package:news/features/news/presentation/bloc/featured_news/featured_news_bloc.dart';
import 'package:news/features/news/presentation/bloc/news/news_bloc.dart';
import 'package:news/features/news/presentation/pages/news_page.dart';
import 'package:news/features/news/domain/entities/entities.dart';
import 'package:news/features/theme/presentation/bloc/theme_bloc.dart';
import '../../../../helpers/mock_data_factory.dart';
import 'news_page_test.mocks.dart';

@GenerateMocks([NewsBloc, FeaturedNewsBloc, ThemeBloc])
void main() {
  group('NewsPage Widget Tests', () {
    late MockNewsBloc mockNewsBloc;
    late MockFeaturedNewsBloc mockFeaturedNewsBloc;
    late MockThemeBloc mockThemeBloc;
    late List<NewsEntity> testNewsList;
    late NewsEntity testFeaturedNews;

    setUp(() {
      mockNewsBloc = MockNewsBloc();
      mockFeaturedNewsBloc = MockFeaturedNewsBloc();
      mockThemeBloc = MockThemeBloc();

      testNewsList = MockNewsFactory.createMockNewsList(count: 5);
      testFeaturedNews = MockNewsFactory.createMockNews(
        title: 'Featured News',
        isFeatured: true,
      );
    });

    testWidgets('displays app bar with title and theme button',
        (tester) async {
      when(mockNewsBloc.state).thenReturn(
        const NewsState.initial(),
      );
      when(mockFeaturedNewsBloc.state).thenReturn(
        const FeaturedNewsState.initial(),
      );
      when(mockThemeBloc.state).thenReturn(
        ThemeState(AppThemeMode.light),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsBloc>.value(value: mockNewsBloc),
            BlocProvider<FeaturedNewsBloc>.value(value: mockFeaturedNewsBloc),
            BlocProvider<ThemeBloc>.value(value: mockThemeBloc),
          ],
          child: MaterialApp(
            home: const NewsPage(),
          ),
        ),
      );

      expect(find.text('News'), findsOneWidget);
      expect(find.byIcon(Icons.brightness_6), findsOneWidget);
    });

    testWidgets('displays loading indicator when loading', (tester) async {
      when(mockNewsBloc.state).thenReturn(
        const NewsState.loading(),
      );
      when(mockFeaturedNewsBloc.state).thenReturn(
        const FeaturedNewsState.loading(),
      );
      when(mockThemeBloc.state).thenReturn(
        ThemeState(AppThemeMode.light),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsBloc>.value(value: mockNewsBloc),
            BlocProvider<FeaturedNewsBloc>.value(value: mockFeaturedNewsBloc),
            BlocProvider<ThemeBloc>.value(value: mockThemeBloc),
          ],
          child: MaterialApp(
            home: const NewsPage(),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('displays "Pull to refresh" in initial state', (tester) async {
      when(mockNewsBloc.state).thenReturn(
        const NewsState.initial(),
      );
      when(mockFeaturedNewsBloc.state).thenReturn(
        const FeaturedNewsState.initial(),
      );
      when(mockThemeBloc.state).thenReturn(
        ThemeState(AppThemeMode.light),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsBloc>.value(value: mockNewsBloc),
            BlocProvider<FeaturedNewsBloc>.value(value: mockFeaturedNewsBloc),
            BlocProvider<ThemeBloc>.value(value: mockThemeBloc),
          ],
          child: MaterialApp(
            home: const NewsPage(),
          ),
        ),
      );

      expect(find.text('Pull to refresh'), findsOneWidget);
    });

    testWidgets('has RefreshIndicator for pull-to-refresh', (tester) async {
      when(mockNewsBloc.state).thenReturn(
        NewsState.success(
          news: testNewsList,
          hasReachedMax: false,
          isMoreLoading: false,
          isCached: false,
        ),
      );
      when(mockFeaturedNewsBloc.state).thenReturn(
        FeaturedNewsState.success(
          news: testFeaturedNews,
          isCached: false,
        ),
      );
      when(mockThemeBloc.state).thenReturn(
        ThemeState(AppThemeMode.light),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsBloc>.value(value: mockNewsBloc),
            BlocProvider<FeaturedNewsBloc>.value(value: mockFeaturedNewsBloc),
            BlocProvider<ThemeBloc>.value(value: mockThemeBloc),
          ],
          child: MaterialApp(
            home: const NewsPage(),
          ),
        ),
      );

      expect(find.byType(RefreshIndicator), findsOneWidget);
    });

    testWidgets('displays "Using Cached Data" when data is cached',
        (tester) async {
      when(mockNewsBloc.state).thenReturn(
        NewsState.success(
          news: testNewsList,
          hasReachedMax: false,
          isMoreLoading: false,
          isCached: true,
        ),
      );
      when(mockFeaturedNewsBloc.state).thenReturn(
        FeaturedNewsState.success(
          news: testFeaturedNews,
          isCached: true,
        ),
      );
      when(mockThemeBloc.state).thenReturn(
        ThemeState(AppThemeMode.light),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsBloc>.value(value: mockNewsBloc),
            BlocProvider<FeaturedNewsBloc>.value(value: mockFeaturedNewsBloc),
            BlocProvider<ThemeBloc>.value(value: mockThemeBloc),
          ],
          child: MaterialApp(
            home: const NewsPage(),
          ),
        ),
      );

      expect(find.text('Using Cached Data'), findsOneWidget);
    });

    testWidgets('displays error with Retry button on failure',
        (tester) async {
      const errorMessage = 'Failed to load news';
      when(mockNewsBloc.state).thenReturn(
        const NewsState.error(message: errorMessage),
      );
      when(mockFeaturedNewsBloc.state).thenReturn(
        const FeaturedNewsState.initial(),
      );
      when(mockThemeBloc.state).thenReturn(
        ThemeState(AppThemeMode.light),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsBloc>.value(value: mockNewsBloc),
            BlocProvider<FeaturedNewsBloc>.value(value: mockFeaturedNewsBloc),
            BlocProvider<ThemeBloc>.value(value: mockThemeBloc),
          ],
          child: MaterialApp(
            home: const NewsPage(),
          ),
        ),
      );

      expect(find.text('Error: $errorMessage'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('has CustomScrollView structure', (tester) async {
      when(mockNewsBloc.state).thenReturn(
        const NewsState.initial(),
      );
      when(mockFeaturedNewsBloc.state).thenReturn(
        const FeaturedNewsState.initial(),
      );
      when(mockThemeBloc.state).thenReturn(
        ThemeState(AppThemeMode.light),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsBloc>.value(value: mockNewsBloc),
            BlocProvider<FeaturedNewsBloc>.value(value: mockFeaturedNewsBloc),
            BlocProvider<ThemeBloc>.value(value: mockThemeBloc),
          ],
          child: MaterialApp(
            home: const NewsPage(),
          ),
        ),
      );

      expect(find.byType(CustomScrollView), findsOneWidget);
    });

    testWidgets('shows "Other News" section title', (tester) async {
      when(mockNewsBloc.state).thenReturn(
        NewsState.success(
          news: testNewsList,
          hasReachedMax: false,
          isMoreLoading: false,
          isCached: false,
        ),
      );
      when(mockFeaturedNewsBloc.state).thenReturn(
        FeaturedNewsState.success(
          news: testFeaturedNews,
          isCached: false,
        ),
      );
      when(mockThemeBloc.state).thenReturn(
        ThemeState(AppThemeMode.light),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsBloc>.value(value: mockNewsBloc),
            BlocProvider<FeaturedNewsBloc>.value(value: mockFeaturedNewsBloc),
            BlocProvider<ThemeBloc>.value(value: mockThemeBloc),
          ],
          child: MaterialApp(
            home: const NewsPage(),
          ),
        ),
      );

      expect(find.text('Other News'), findsOneWidget);
    });

    testWidgets('shows "No News yet" message when list is empty',
        (tester) async {
      when(mockNewsBloc.state).thenReturn(
        const NewsState.success(
          news: [],
          hasReachedMax: false,
          isMoreLoading: false,
          isCached: false,
        ),
      );
      when(mockFeaturedNewsBloc.state).thenReturn(
        FeaturedNewsState.success(
          news: testFeaturedNews,
          isCached: false,
        ),
      );
      when(mockThemeBloc.state).thenReturn(
        ThemeState(AppThemeMode.light),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsBloc>.value(value: mockNewsBloc),
            BlocProvider<FeaturedNewsBloc>.value(value: mockFeaturedNewsBloc),
            BlocProvider<ThemeBloc>.value(value: mockThemeBloc),
          ],
          child: MaterialApp(
            home: const NewsPage(),
          ),
        ),
      );

      expect(find.text('No News yet.'), findsOneWidget);
    });

    testWidgets('renders SliverAppBar with pinned property', (tester) async {
      when(mockNewsBloc.state).thenReturn(
        const NewsState.initial(),
      );
      when(mockFeaturedNewsBloc.state).thenReturn(
        const FeaturedNewsState.initial(),
      );
      when(mockThemeBloc.state).thenReturn(
        ThemeState(AppThemeMode.light),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsBloc>.value(value: mockNewsBloc),
            BlocProvider<FeaturedNewsBloc>.value(value: mockFeaturedNewsBloc),
            BlocProvider<ThemeBloc>.value(value: mockThemeBloc),
          ],
          child: MaterialApp(
            home: const NewsPage(),
          ),
        ),
      );

      expect(find.byType(SliverAppBar), findsOneWidget);
    });

    testWidgets('shows "Load More" button when more news available',
        (tester) async {
      when(mockNewsBloc.state).thenReturn(
        NewsState.success(
          news: testNewsList,
          hasReachedMax: false,
          isMoreLoading: false,
          isCached: false,
        ),
      );
      when(mockFeaturedNewsBloc.state).thenReturn(
        FeaturedNewsState.success(
          news: testFeaturedNews,
          isCached: false,
        ),
      );
      when(mockThemeBloc.state).thenReturn(
        ThemeState(AppThemeMode.light),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsBloc>.value(value: mockNewsBloc),
            BlocProvider<FeaturedNewsBloc>.value(value: mockFeaturedNewsBloc),
            BlocProvider<ThemeBloc>.value(value: mockThemeBloc),
          ],
          child: MaterialApp(
            home: const NewsPage(),
          ),
        ),
      );

      expect(find.text('Load More'), findsOneWidget);
    });

    testWidgets('shows "No More Articles" when all loaded', (tester) async {
      when(mockNewsBloc.state).thenReturn(
        NewsState.success(
          news: testNewsList,
          hasReachedMax: true,
          isMoreLoading: false,
          isCached: false,
        ),
      );
      when(mockFeaturedNewsBloc.state).thenReturn(
        FeaturedNewsState.success(
          news: testFeaturedNews,
          isCached: false,
        ),
      );
      when(mockThemeBloc.state).thenReturn(
        ThemeState(AppThemeMode.light),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsBloc>.value(value: mockNewsBloc),
            BlocProvider<FeaturedNewsBloc>.value(value: mockFeaturedNewsBloc),
            BlocProvider<ThemeBloc>.value(value: mockThemeBloc),
          ],
          child: MaterialApp(
            home: const NewsPage(),
          ),
        ),
      );

      expect(find.text('No More Articles.'), findsOneWidget);
    });
  });
}
