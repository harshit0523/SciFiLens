import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:scifilens/services/content_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'loads the full remote movie list, resolves posters, and caches it',
    () async {
      final payloads = _payloads();
      final repository = ContentRepository(
        client: MockClient((request) async {
          return http.Response(payloads[request.url.pathSegments.last]!, 200);
        }),
      );

      final live = await repository.load();

      expect(live.movies, hasLength(12));
      expect(live.movies.first.title, 'Movie 1');
      expect(
        live.movies.first.posterUrl,
        'https://scifilens.vercel.app/images/posters/1-movie.jpg',
      );
      expect(live.movies.first.rating, 4.5);
      expect(live.triviaQuestions.first.difficulty, 'Easy');

      final offlineRepository = ContentRepository(
        client: MockClient((request) async {
          throw http.ClientException('offline', request.url);
        }),
      );
      final cached = await offlineRepository.load();

      expect(cached.isLiveContent, isFalse);
      expect(cached.movies, hasLength(12));
      expect(cached.movies.first.title, 'Movie 1');
    },
  );

  test(
    'falls back to the local catalog when remote content is unavailable',
    () async {
      final repository = ContentRepository(
        client: MockClient((request) async {
          throw http.ClientException('offline', request.url);
        }),
      );

      final catalog = await repository.load();

      expect(catalog.isLiveContent, isFalse);
      expect(catalog.hasFullCatalog, isFalse);
      expect(catalog.movies, isNotEmpty);
      expect(catalog.concepts, isNotEmpty);
    },
  );
}

Map<String, String> _payloads() => {
  'movies.json': jsonEncode({
    'movies': List.generate(
      8,
      (index) => {
        'id': index + 1,
        'title': 'Movie ${index + 1}',
        'year': 2000 + index,
        'genre': 'Science Fiction',
        'posterUrl': 'images/posters/${index + 1}-movie.jpg',
        'description': 'A remote movie description.',
        'scientificAccuracy': 4.5,
        'concepts': ['Relativity'],
        'accuracy': {'movie': 'Film analysis', 'reality': 'Scientific reality'},
      },
    ),
  }),
  'science-concepts.json': jsonEncode({'concepts': []}),
  'what-if.json': jsonEncode({'scenarios': []}),
  'experiments.json': jsonEncode({'experiments': []}),
  'movie-simulations.json': jsonEncode({'simulations': []}),
  'quiz-questions.json': jsonEncode({
    'questions': [
      {
        'id': 1,
        'question': 'Question?',
        'options': ['A', 'B', 'C'],
        'correct': 1,
        'explanation': 'Explanation.',
        'difficulty': 'easy',
      },
    ],
  }),
  'quiz-config.json': jsonEncode({'questions': [], 'scientists': []}),
};
