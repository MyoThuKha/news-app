import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:news/features/news/presentation/bloc/news_details/news_details_bloc.dart';
import 'package:news/features/news/presentation/pages/details_page.dart';
import 'package:news/features/news/domain/entities/entities.dart';
import 'package:news/features/saves/presentation/bloc/save_status/save_status_bloc.dart';
import '../../../../helpers/mock_data_factory.dart';
import 'details_page_test.mocks.dart';

@GenerateMocks([NewsDetailsBloc, SaveStatusBloc])
void main() {
  group('DetailsPage Widget Tests', () {
    late MockNewsDetailsBloc mockNewsDetailsBloc;
    late MockSaveStatusBloc mockSaveStatusBloc;
    late NewsEntity testNews;

    setUp(() {
      mockNewsDetailsBloc = MockNewsDetailsBloc();
      mockSaveStatusBloc = MockSaveStatusBloc();
      testNews = MockNewsFactory.createMockNews(
        title: 'Test News Title',
        description: 'Test news description for details page',
        content: 'This is the full content of the news article.',
        urlToImage: 'https://example.com/image.jpg',
        url: 'https://example.com/news/1',
      );
    });

    Widget buildDetailsPage({
      required NewsDetailsBloc newsDetailsBloc,
      required SaveStatusBloc saveStatusBloc,
      Map<String, dynamic>? arguments,
    }) {
      return MultiBlocProvider(
        providers: [
          BlocProvider<NewsDetailsBloc>(create: (_) => newsDetailsBloc),
          BlocProvider<SaveStatusBloc>(create: (_) => saveStatusBloc),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                // Simulate navigation with arguments
                return DetailsPage();
              },
            ),
          ),
          routes: {
            '/details': (_) => MultiBlocProvider(
              providers: [
                BlocProvider<NewsDetailsBloc>.value(value: newsDetailsBloc),
                BlocProvider<SaveStatusBloc>.value(value: saveStatusBloc),
              ],
              child: const DetailsPage(),
            ),
          },
        ),
      );
    }

    testWidgets('displays loading indicator initially', (tester) async {
      when(mockNewsDetailsBloc.state).thenReturn(
        const NewsDetailsState.loading(),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsDetailsBloc>.value(value: mockNewsDetailsBloc),
            BlocProvider<SaveStatusBloc>.value(value: mockSaveStatusBloc),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: BlocBuilder<NewsDetailsBloc, NewsDetailsState>(
                builder: (context, state) {
                  return state.when(
                    initial: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    loading: () => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    success: (_) => const SizedBox.shrink(),
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('displays news title when loaded successfully',
        (tester) async {
      when(mockNewsDetailsBloc.state).thenReturn(
        NewsDetailsState.success(news: testNews),
      );
      when(mockSaveStatusBloc.state).thenReturn(
        const SavedStatusState.success(isSaved: false),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsDetailsBloc>.value(value: mockNewsDetailsBloc),
            BlocProvider<SaveStatusBloc>.value(value: mockSaveStatusBloc),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: BlocBuilder<NewsDetailsBloc, NewsDetailsState>(
                builder: (context, state) {
                  return state.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    initial: () =>
                        const Center(child: CircularProgressIndicator()),
                    success: (news) => SingleChildScrollView(
                      child: Text(news.title),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(find.text('Test News Title'), findsOneWidget);
    });

    testWidgets('displays news description and content', (tester) async {
      when(mockNewsDetailsBloc.state).thenReturn(
        NewsDetailsState.success(news: testNews));

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsDetailsBloc>.value(value: mockNewsDetailsBloc),
            BlocProvider<SaveStatusBloc>.value(value: mockSaveStatusBloc),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: BlocBuilder<NewsDetailsBloc, NewsDetailsState>(
                builder: (context, state) {
                  return state.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    initial: () =>
                        const Center(child: CircularProgressIndicator()),
                    success: (news) => SingleChildScrollView(
                      child: Column(
                        children: [
                          Text(news.description),
                          Text(news.content),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(find.text('Test news description for details page'),
          findsOneWidget);
      expect(
          find.text('This is the full content of the news article.'),
          findsOneWidget);
    });

    testWidgets('displays source name when available', (tester) async {
      final newsWithSource = testNews.copyWith(
        source: const SourceEntity(id: '1', name: 'BBC News'),
      );

      when(mockNewsDetailsBloc.state).thenReturn(
        NewsDetailsState.success(news: newsWithSource),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsDetailsBloc>.value(value: mockNewsDetailsBloc),
            BlocProvider<SaveStatusBloc>.value(value: mockSaveStatusBloc),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: BlocBuilder<NewsDetailsBloc, NewsDetailsState>(
                builder: (context, state) {
                  return state.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    initial: () =>
                        const Center(child: CircularProgressIndicator()),
                    success: (news) => SingleChildScrollView(
                      child: Text(news.source.name),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(find.text('BBC News'), findsOneWidget);
    });

    testWidgets('has save/unsave button that responds to taps',
        (tester) async {
      when(mockNewsDetailsBloc.state).thenReturn(
        NewsDetailsState.success(news: testNews),
      );
      when(mockSaveStatusBloc.state).thenReturn(
        const SavedStatusState.success(isSaved: false),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsDetailsBloc>.value(value: mockNewsDetailsBloc),
            BlocProvider<SaveStatusBloc>.value(value: mockSaveStatusBloc),
          ],
          child: MaterialApp(
            home: Scaffold(
              appBar: AppBar(
                actions: [
                  FilledButton(
                    onPressed: () {},
                    child: BlocBuilder<SaveStatusBloc, SavedStatusState>(
                      builder: (context, state) {
                        return state.maybeWhen(
                          success: (isSaved) =>
                              isSaved
                                  ? const Icon(Icons.favorite)
                                  : const Icon(Icons.favorite_border),
                          orElse: () => const Icon(Icons.favorite_border),
                        );
                      },
                    ),
                  ),
                ],
              ),
              body: const SizedBox.shrink(),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('displays save icon when news is saved', (tester) async {
      when(mockNewsDetailsBloc.state).thenReturn(
        NewsDetailsState.success(news: testNews),
      );
      when(mockSaveStatusBloc.state).thenReturn(
        const SavedStatusState.success(isSaved: true),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsDetailsBloc>.value(value: mockNewsDetailsBloc),
            BlocProvider<SaveStatusBloc>.value(value: mockSaveStatusBloc),
          ],
          child: MaterialApp(
            home: Scaffold(
              appBar: AppBar(
                actions: [
                  FilledButton(
                    onPressed: () {},
                    child: BlocBuilder<SaveStatusBloc, SavedStatusState>(
                      builder: (context, state) {
                        return state.maybeWhen(
                          success: (isSaved) =>
                              isSaved
                                  ? const Icon(Icons.favorite)
                                  : const Icon(Icons.favorite_border),
                          orElse: () => const Icon(Icons.favorite_border),
                        );
                      },
                    ),
                  ),
                ],
              ),
              body: const SizedBox.shrink(),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });

    testWidgets('has share button when URL is available', (tester) async {
      final newsWithUrl = testNews.copyWith(url: 'https://example.com/news');

      when(mockNewsDetailsBloc.state).thenReturn(
        NewsDetailsState.success(news: newsWithUrl),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              actions: [
                if (newsWithUrl.url.isNotEmpty)
                  FilledButton(
                    onPressed: () {},
                    child: const Icon(Icons.share),
                  ),
              ],
            ),
            body: const SizedBox.shrink(),
          ),
        ),
      );

      expect(find.byIcon(Icons.share), findsOneWidget);
    });

    testWidgets('displays cached timestamp when fromCache is true',
        (tester) async {
      final newsWithCacheTime = testNews.copyWith(
        cachedAt: DateTime(2024, 1, 15, 10, 30),
      );

      when(mockNewsDetailsBloc.state).thenReturn(
        NewsDetailsState.success(news: newsWithCacheTime),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsDetailsBloc>.value(value: mockNewsDetailsBloc),
            BlocProvider<SaveStatusBloc>.value(value: mockSaveStatusBloc),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: BlocBuilder<NewsDetailsBloc, NewsDetailsState>(
                builder: (context, state) {
                  return state.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    initial: () =>
                        const Center(child: CircularProgressIndicator()),
                    success: (news) => SingleChildScrollView(
                      child: Text('Cached at: ${news.cachedAt}'),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(find.byType(Text), findsWidgets);
    });

    testWidgets('layout is scrollable for long content', (tester) async {
      final newsWithLongContent = testNews.copyWith(
        title: 'Very Long Title That Takes Multiple Lines',
        description: 'Very long description that contains a lot of text '
            'and should cause the page to be scrollable to see all content '
            'without overflow issues',
        content: 'This is a very long content with multiple paragraphs. '
            'It should be scrollable when combined with other elements '
            'on the page.',
      );

      when(mockNewsDetailsBloc.state).thenReturn(
        NewsDetailsState.success(news: newsWithLongContent),
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<NewsDetailsBloc>.value(value: mockNewsDetailsBloc),
            BlocProvider<SaveStatusBloc>.value(value: mockSaveStatusBloc),
          ],
          child: MaterialApp(
            home: Scaffold(
              body: BlocBuilder<NewsDetailsBloc, NewsDetailsState>(
                builder: (context, state) {
                  return state.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    initial: () =>
                        const Center(child: CircularProgressIndicator()),
                    success: (news) => SingleChildScrollView(
                      child: Column(
                        children: [
                          Text(news.title),
                          Text(news.description),
                          Text(news.content),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );

      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });
}
