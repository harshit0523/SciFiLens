// Loads and parses public learning feeds, with cached and bundled content for offline use.
import 'dart:async'; // Supports starting the refresh without delaying the cached catalog.
import 'dart:convert'; // JSON and text encoding/decoding for saved data and API messages.

import 'package:flutter/foundation.dart'; // Flutter diagnostics and build-mode information.
import 'package:http/http.dart'
    as http; // HTTP networking for requests to public content feeds.
import 'package:shared_preferences/shared_preferences.dart'; // Small local settings and cached values stored on the device.

import '../data/catalog.dart'
    as local; // Bundled offline movies, concepts, scenarios, and experiments.
import '../data/quiz_bank.dart'
    as local_quiz; // Bundled offline quiz categories and question records.
import '../data/recent_movies.dart'
    as recent; // Extra curated movie records used as recent-film content.
import '../models/learning_content.dart'; // Typed classes describing movies, concepts, and quiz content.

// One combined, typed collection of the learning content needed by all app screens.
class SciFiCatalog {
  const SciFiCatalog({
    required this.movies,
    required this.concepts,
    required this.scenarios,
    required this.triviaQuestions,
    required this.scientistQuestions,
    required this.scientistArchetypes,
    required this.labActivities,
    required this.isLiveContent,
    required this.hasFullCatalog,
  });

  final List<Movie> movies;
  final List<ScienceConcept> concepts;
  final List<WhatIfScenario> scenarios;
  final List<QuizQuestion> triviaQuestions;
  final List<ScientistQuizQuestion> scientistQuestions;
  final List<ScientistArchetype> scientistArchetypes;
  final List<LabActivity> labActivities;
  final bool isLiveContent;
  final bool hasFullCatalog;

  factory SciFiCatalog.offline() => const SciFiCatalog(
    movies: [...local.movies, ...recent.recentMovies],
    concepts: local.concepts,
    scenarios: local.scenarios,
    triviaQuestions: local_quiz.quizBank,
    scientistQuestions: [],
    scientistArchetypes: [],
    labActivities: [],
    isLiveContent: false,
    hasFullCatalog: false,
  );
}

// Downloads public JSON feeds, parses them, caches results, and falls back offline.
class ContentRepository {
  ContentRepository({http.Client? client}) : _client = client ?? http.Client();

  static const _website = 'https://scifilens.vercel.app/';
  static const _cachePrefix = 'scifilens.website-content.v1.';
  static const _timeout = Duration(seconds: 12);

  final http.Client _client;

  // Load separate content feeds concurrently, then combine them into one catalog.
  /// Returns saved content immediately, then refreshes it from the website.
  /// If this is a first launch with no cache, it waits for the initial download.
  Future<SciFiCatalog> load({
    void Function()? onBackgroundRefreshStarted,
    void Function(SciFiCatalog catalog)? onRefreshed,
  }) async {
    final cached = await Future.wait([
      _loadCachedDataset('movies.json', 'movies'),
      _loadCachedDataset('science-concepts.json', 'concepts'),
      _loadCachedDataset('what-if.json', 'scenarios'),
      _loadCachedDataset('experiments.json', 'experiments'),
      _loadCachedDataset('movie-simulations.json', 'simulations'),
      _loadCachedDataset('quiz-questions.json', 'questions'),
      _loadCachedDataset('quiz-config.json', 'questions'),
    ]);
    final hasAnyCache = cached.any((dataset) => dataset.value != null);
    if (!hasAnyCache) return _loadFreshCatalog();

    final cachedCatalog = _catalogFrom(cached);
    onBackgroundRefreshStarted?.call();
    // Keep the cached catalog visible while fresh website data downloads.
    unawaited(
      _loadFreshCatalog()
          .then((catalog) => onRefreshed?.call(catalog))
          .catchError((Object error) {
            debugPrint('SciFiLens content refresh failed: $error');
          }),
    );
    return cachedCatalog;
  }

  Future<SciFiCatalog> _loadFreshCatalog() async {
    final datasets = await Future.wait([
      _loadDataset('movies.json', 'movies'),
      _loadDataset('science-concepts.json', 'concepts'),
      _loadDataset('what-if.json', 'scenarios'),
      _loadDataset('experiments.json', 'experiments'),
      _loadDataset('movie-simulations.json', 'simulations'),
      _loadDataset('quiz-questions.json', 'questions'),
      _loadDataset('quiz-config.json', 'questions'),
    ]);
    return _catalogFrom(datasets);
  }

  Future<_LoadedDataset> _loadCachedDataset(String file, String key) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString('$_cachePrefix$file');
      if (raw == null) return const _LoadedDataset(null, isLive: false);
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic> && decoded.containsKey(key)) {
        return _LoadedDataset(decoded, isLive: false);
      }
    } on Exception catch (error) {
      debugPrint('SciFiLens content cache $file is unavailable: $error');
    }
    return const _LoadedDataset(null, isLive: false);
  }

  SciFiCatalog _catalogFrom(List<_LoadedDataset> datasets) {
    final movies = datasets[0];
    final concepts = datasets[1];
    final scenarios = datasets[2];
    final experiments = datasets[3];
    final simulations = datasets[4];
    final trivia = datasets[5];
    final scientistQuiz = datasets[6];

    final movieRecords = _records(movies.value, 'movies');
    final conceptRecords = _records(concepts.value, 'concepts');
    final scenarioRecords = _records(scenarios.value, 'scenarios');
    final experimentRecords = _records(experiments.value, 'experiments');
    final simulationRecords = _records(simulations.value, 'simulations');
    final triviaRecords = _records(trivia.value, 'questions');

    final quizRoot = scientistQuiz.value;
    final scientistRoot = quizRoot is Map<String, dynamic>
        ? quizRoot
        : const <String, dynamic>{};
    final scientistQuestionRecords = _records(scientistRoot, 'questions');
    final scientistArchetypeRecords = _records(scientistRoot, 'scientists');

    return SciFiCatalog(
      movies: movieRecords.isEmpty
          ? [...local.movies, ...recent.recentMovies]
          : _withRecentMovies(movieRecords.map(_movieFromWebsite).toList()),
      concepts: conceptRecords.isEmpty
          ? local.concepts
          : conceptRecords.map(_conceptFromWebsite).toList(growable: false),
      scenarios: scenarioRecords.isEmpty
          ? local.scenarios
          : scenarioRecords.map(_scenarioFromWebsite).toList(growable: false),
      triviaQuestions: [
        if (triviaRecords.isNotEmpty) ...triviaRecords.map(_triviaFromWebsite),
        ...local_quiz.quizBank,
      ],
      scientistQuestions: scientistQuestionRecords
          .map(_scientistQuestionFromWebsite)
          .toList(growable: false),
      scientistArchetypes: scientistArchetypeRecords
          .map(_scientistArchetypeFromWebsite)
          .toList(growable: false),
      labActivities: [
        ...experimentRecords.map((record) => _labFromWebsite(record)),
        ...simulationRecords.map((record) => _labFromWebsite(record)),
      ],
      isLiveContent: datasets.every((dataset) => dataset.isLive),
      hasFullCatalog:
          movieRecords.length > local.movies.length &&
          conceptRecords.length > local.concepts.length &&
          scenarioRecords.length > local.scenarios.length &&
          scientistQuestionRecords.isNotEmpty &&
          experimentRecords.isNotEmpty &&
          simulationRecords.isNotEmpty,
    );
  }

  Future<_LoadedDataset> _loadDataset(String file, String key) async {
    final cacheKey = '$_cachePrefix$file';
    try {
      final response = await _client
          .get(
            Uri.parse(
              '$_website'
              'data/$file',
            ),
          )
          .timeout(_timeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw http.ClientException(
          'Website content request failed (${response.statusCode})',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic> || !decoded.containsKey(key)) {
        throw const FormatException('Website content has an unexpected shape.');
      }
      try {
        final preferences = await SharedPreferences.getInstance();
        await preferences.setString(cacheKey, response.body);
      } on Exception catch (cacheError) {
        debugPrint('SciFiLens content: could not cache $file: $cacheError');
      }
      return _LoadedDataset(decoded, isLive: true);
    } on Exception catch (error) {
      debugPrint('SciFiLens content: $file could not be refreshed: $error');
      try {
        final preferences = await SharedPreferences.getInstance();
        final cached = preferences.getString(cacheKey);
        if (cached != null) {
          final decoded = jsonDecode(cached);
          if (decoded is Map<String, dynamic> && decoded.containsKey(key)) {
            return _LoadedDataset(decoded, isLive: false);
          }
        }
      } on Exception catch (cacheError) {
        debugPrint('SciFiLens content cache $file is unavailable: $cacheError');
      }
      return const _LoadedDataset(null, isLive: false);
    }
  }

  static List<Movie> _withRecentMovies(List<Movie> websiteMovies) {
    String normalize(String value) =>
        value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

    final existing = websiteMovies
        .map((movie) => normalize(movie.title))
        .toSet();
    return [
      ...websiteMovies,
      ...recent.recentMovies.where(
        (movie) => !existing.contains(normalize(movie.title)),
      ),
    ];
  }

  static List<Map<String, dynamic>> _records(Object? root, String key) {
    if (root is! Map<String, dynamic>) return const <Map<String, dynamic>>[];
    final value = root[key];
    if (value is! List) return const [];
    return value.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  static String _string(Object? value, [String fallback = '']) {
    if (value is String) return value;
    if (value is num) return value.toString();
    return fallback;
  }

  static int _int(Object? value, [int fallback = 0]) =>
      value is num ? value.toInt() : fallback;

  static double _double(Object? value, [double fallback = 0]) =>
      value is num ? value.toDouble() : fallback;

  static List<String> _strings(Object? value) => value is List
      ? value.whereType<String>().toList(growable: false)
      : const [];

  static List<Map<String, dynamic>> _maps(Object? value) => value is List
      ? value.whereType<Map<String, dynamic>>().toList(growable: false)
      : const [];

  static String _legacyMovieId(String title) => switch (title.toLowerCase()) {
    'interstellar' => 'interstellar',
    'the martian' => 'the-martian',
    'arrival' => 'arrival',
    'her' => 'her',
    'gravity' => 'gravity',
    'big hero 6' => 'big-hero-6',
    _ => '',
  };

  static String _legacyConceptId(String title) => switch (title.toLowerCase()) {
    'gravity' => 'gravity',
    'finding other worlds' => 'exoplanets',
    'artificial intelligence' => 'ai',
    'quantum mechanics' => 'quantum',
    'waves & signals' => 'waves',
    'biotechnology' => 'biotech',
    'robots that sense and respond' => 'robotics',
    'time and relativity' => 'time-dilation',
    _ => '',
  };

  static Movie _movieFromWebsite(Map<String, dynamic> json) {
    final title = _string(json['title'], 'Untitled movie');
    final imagePath = _string(json['posterUrl']);
    final posterUrl = imagePath.isEmpty
        ? null
        : Uri.parse(_website).resolve(imagePath).toString();
    final posterColor = json['posterColor'];
    final gradientStart = posterColor is Map<String, dynamic>
        ? _string(posterColor['from'])
        : '';
    final notes = _maps(json['scientificConcepts'])
        .map(
          (item) => MovieScienceNote(
            name: _string(item['name'], 'Scientific concept'),
            explanation: _string(item['explanation']),
          ),
        )
        .toList(growable: false);
    final accuracy = json['accuracy'];
    final accuracyData = accuracy is Map<String, dynamic>
        ? accuracy
        : const <String, dynamic>{};
    final legacyId = _legacyMovieId(title);
    return Movie(
      id: _string(json['id'], '0'),
      title: title,
      year: _int(json['year']),
      genre: _string(json['genre']),
      tagline: _string(json['description']),
      science: _strings(json['concepts']).join(', '),
      getsRight: _string(accuracyData['movie']),
      getsWrong: _string(accuracyData['reality']),
      color: _parseColor(gradientStart),
      director: _string(json['director']),
      poster: _string(json['poster'], '🎬'),
      posterUrl: posterUrl,
      description: _string(json['description']),
      rating: _double(json['scientificAccuracy']),
      concepts: _strings(json['concepts']),
      accuracyMovie: _string(accuracyData['movie']),
      accuracyReality: _string(accuracyData['reality']),
      scientificConcepts: notes,
      relatedMovieIds: (json['relatedMovies'] is List)
          ? (json['relatedMovies'] as List)
                .map((item) => item.toString())
                .toList(growable: false)
          : const [],
      legacyId: legacyId.isEmpty ? null : legacyId,
    );
  }

  static ScienceConcept _conceptFromWebsite(Map<String, dynamic> json) {
    final title = _string(json['title'], 'Science concept');
    final levels = json['levels'] is Map<String, dynamic>
        ? json['levels'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final formula = _string(json['formula']);
    final applications = _strings(json['applications']);
    final relatedTitles = _strings(json['relatedMovieTitles']);
    final legacyId = _legacyConceptId(title);
    return ScienceConcept(
      id: _string(json['id'], '0'),
      title: title,
      category: _string(json['category'], 'Science'),
      summary: _string(json['description']),
      detail: _string(levels['deepScience'], _string(json['description'])),
      application: applications.join(' · '),
      movie: relatedTitles.isEmpty ? 'SciFiLens' : relatedTitles.first,
      difficulty: switch (_string(json['difficulty']).toLowerCase()) {
        'beginner' || 'easy' => 'Easy',
        'advanced' || 'hard' => 'Hard',
        'intermediate' || 'medium' => 'Medium',
        _ => 'Medium',
      },
      icon: _string(json['icon'], '⚛️'),
      confidence: _string(json['confidenceLabel'], 'Established Science'),
      formula: formula.isEmpty ? null : formula,
      beginner: _string(levels['beginner']),
      explorer: _string(levels['explorer']),
      deepScience: _string(levels['deepScience']),
      applications: applications,
      relatedMovieTitles: relatedTitles,
      legacyId: legacyId.isEmpty ? null : legacyId,
    );
  }

  static WhatIfScenario _scenarioFromWebsite(Map<String, dynamic> json) {
    final title = _string(json['title'], 'WHAT IF?');
    final levels = json['levels'] is Map<String, dynamic>
        ? json['levels'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return WhatIfScenario(
      id: _string(json['id'], '0'),
      question: title,
      intro: _string(json['hook']),
      assumption: _string(json['couldItHappen']),
      steps: [
        _string(json['immediateEffect']),
        _string(json['firstFewHours']),
        _string(json['daysAndWeeksLater']),
        _string(json['longTermConsequences']),
      ].where((step) => step.isNotEmpty).toList(growable: false),
      conclusion: _string(json['couldItHappen']),
      category: _string(json['category'], 'Space & Physics'),
      icon: _string(json['icon'], '🌌'),
      hook: _string(json['hook']),
      classification: _string(json['classification'], 'Theoretically Possible'),
      classificationLevel: _string(json['classificationLevel'], 'theoretical'),
      immediateEffect: _string(json['immediateEffect']),
      firstFewHours: _string(json['firstFewHours']),
      daysAndWeeksLater: _string(json['daysAndWeeksLater']),
      longTermConsequences: _string(json['longTermConsequences']),
      scienceBehindIt: _string(json['scienceBehindIt']),
      couldItHappen: _string(json['couldItHappen']),
      formula: _string(json['formula']).isEmpty
          ? null
          : _string(json['formula']),
      beginner: _string(levels['beginner']),
      explorer: _string(levels['explorer']),
      deepScience: _string(levels['deepScience']),
      keyConcepts: _maps(json['keyConcepts'])
          .map((concept) => _string(concept['name']))
          .where((name) => name.isNotEmpty)
          .toList(growable: false),
      relatedMovieTitles: _strings(json['relatedMovieTitles']),
    );
  }

  static QuizQuestion _triviaFromWebsite(Map<String, dynamic> json) {
    final options = _strings(json['options']);
    final correct = _int(json['correct'], -1);
    if (options.length < 2 || correct < 0 || correct >= options.length) {
      throw FormatException(
        'Quiz question ${json['id']} has invalid options or answer index.',
      );
    }
    return QuizQuestion(
      prompt: _string(json['question']),
      options: options,
      answerIndex: correct,
      explanation: _string(json['explanation']),
      category: _normalizeQuizCategory(
        _string(
          json['category'],
          _string(json['topic'], _string(json['genre'])),
        ),
      ),
      difficulty: switch (_string(json['difficulty']).trim().toLowerCase()) {
        'easy' || 'beginner' => 'Easy',
        'hard' || 'advanced' => 'Hard',
        'medium' || 'intermediate' => 'Medium',
        _ => 'Medium',
      },
      movieConnection: _string(json['movieConnection']),
    );
  }

  static String _normalizeQuizCategory(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) return 'Movie Science';
    for (final category in local_quiz.quizCategories) {
      if (category.toLowerCase() == normalized.toLowerCase()) return category;
    }
    return normalized;
  }

  static ScientistQuizQuestion _scientistQuestionFromWebsite(
    Map<String, dynamic> json,
  ) {
    final options = _maps(json['options'])
        .map((option) {
          final rawWeights = option['weights'];
          final weights = <String, double>{};
          if (rawWeights is Map<String, dynamic>) {
            for (final entry in rawWeights.entries) {
              if (entry.value is num) {
                weights[entry.key] = (entry.value as num).toDouble();
              }
            }
          }
          return ScientistQuizOption(
            text: _string(option['text']),
            weights: weights,
          );
        })
        .toList(growable: false);
    return ScientistQuizQuestion(
      id: _string(json['id']),
      category: _string(json['category'], 'Research Scenario'),
      text: _string(json['text']),
      options: options,
    );
  }

  static ScientistArchetype _scientistArchetypeFromWebsite(
    Map<String, dynamic> json,
  ) {
    final rawVector = json['vector'];
    final vector = <String, double>{};
    if (rawVector is Map<String, dynamic>) {
      for (final entry in rawVector.entries) {
        if (entry.value is num) {
          vector[entry.key] = (entry.value as num).toDouble();
        }
      }
    }
    final twin = json['cinematicTwin'] is Map<String, dynamic>
        ? json['cinematicTwin'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return ScientistArchetype(
      id: _string(json['id']),
      name: _string(json['name']),
      title: _string(json['title']),
      icon: _string(json['icon'], '🔬'),
      tagline: _string(json['tagline']),
      bio: _string(json['bio']),
      quote: _string(json['quote']),
      vector: vector,
      cinematicCharacter: _string(twin['character']),
      cinematicMovie: _string(twin['movie']),
      cinematicDescription: _string(twin['description']),
      recommendedMovieIds: (json['recommendedMovies'] is List)
          ? (json['recommendedMovies'] as List)
                .map((item) => item.toString())
                .toList(growable: false)
          : const [],
    );
  }

  static LabActivity _labFromWebsite(Map<String, dynamic> json) {
    final id = _string(json['id'], '0');
    return LabActivity(
      id: id,
      title: _string(json['title'], 'Interactive science model'),
      icon: _string(json['icon'], '🔬'),
      description: _string(json['description']),
      category: _string(json['category'], 'Physics'),
      difficulty: _string(json['difficulty'], 'Intermediate'),
      formula: _string(json['formula']),
      explanation: _string(json['explanation']),
      relatedMovies: _strings(json['relatedMovies']),
      sceneFilm: _string(json['sceneFilm']).isEmpty
          ? null
          : _string(json['sceneFilm']),
      controls: _maps(json['controls']),
      presets: _maps(json['presets']),
      results: _maps(json['results']),
      simulationIndex: json['simulationIndex'] is num
          ? (json['simulationIndex'] as num).toInt()
          : null,
    );
  }

  static int _parseColor(String value) {
    final normalized = value.replaceFirst('#', '');
    final parsed = int.tryParse(normalized, radix: 16);
    return parsed == null ? 0xFF334155 : 0xFF000000 | parsed;
  }
}

class _LoadedDataset {
  const _LoadedDataset(this.value, {required this.isLive});

  final Object? value;
  final bool isLive;
}
