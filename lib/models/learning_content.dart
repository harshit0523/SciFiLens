/// Data models describe the movies, concepts, scenarios, and questions shown by the app.
class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.genre,
    required this.tagline,
    required this.science,
    required this.getsRight,
    required this.getsWrong,
    required this.color,
    this.director = '',
    this.poster = '🎬',
    this.posterUrl,
    this.description = '',
    this.rating,
    this.concepts = const [],
    this.accuracyMovie = '',
    this.accuracyReality = '',
    this.scientificConcepts = const [],
    this.relatedMovieIds = const [],
    this.legacyId,
  });

  final String id;
  final String title;
  final int year;
  final String genre;
  final String tagline;
  final String science;
  final String getsRight;
  final String getsWrong;
  final int color;
  final String director;
  // Emoji/icon fallback shown when a poster URL is missing or fails to load.
  final String poster;
  // Optional internet image URL; kept separate so offline fallback still works.
  final String? posterUrl;
  final String description;
  final double? rating;
  final List<String> concepts;
  final String accuracyMovie;
  final String accuracyReality;
  final List<MovieScienceNote> scientificConcepts;
  final List<String> relatedMovieIds;
  final String? legacyId;

  bool isSaved(Set<String> savedIds) =>
      savedIds.contains(id) ||
      (legacyId != null && savedIds.contains(legacyId));
}

class MovieScienceNote {
  const MovieScienceNote({required this.name, required this.explanation});

  final String name;
  final String explanation;
}

class ScienceConcept {
  const ScienceConcept({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.detail,
    required this.application,
    required this.movie,
    this.difficulty = 'Intermediate',
    this.icon = '⚛️',
    this.confidence = 'Established Science',
    this.formula,
    this.beginner,
    this.explorer,
    this.deepScience,
    this.applications = const [],
    this.relatedMovieTitles = const [],
    this.videos = const [],
    this.legacyId,
  });

  final String id;
  final String title;
  final String category;
  final String summary;
  final String detail;
  final String application;
  final String movie;
  final String difficulty;
  final String icon;
  final String confidence;
  final String? formula;
  final String? beginner;
  final String? explorer;
  final String? deepScience;
  final List<String> applications;
  final List<String> relatedMovieTitles;
  final List<ConceptVideo> videos;
  final String? legacyId;

  bool isLiked(Set<String> likedIds) =>
      likedIds.contains(id) ||
      (legacyId != null && likedIds.contains(legacyId));
}

class ConceptVideo {
  const ConceptVideo({
    required this.title,
    required this.url,
    this.source = '',
  });

  final String title;
  final String url;
  final String source;

  String? get youtubeId {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    if (uri.host == 'youtu.be') {
      return uri.pathSegments.isEmpty ? null : uri.pathSegments.first;
    }
    if (uri.host.contains('youtube.com')) return uri.queryParameters['v'];
    return null;
  }
}

class WhatIfScenario {
  const WhatIfScenario({
    required this.id,
    required this.question,
    required this.intro,
    required this.assumption,
    required this.steps,
    required this.conclusion,
    this.category = 'Space & Physics',
    this.icon = '🌌',
    this.hook = '',
    this.classification = 'Theoretically Possible',
    this.classificationLevel = 'theoretical',
    this.immediateEffect = '',
    this.firstFewHours = '',
    this.daysAndWeeksLater = '',
    this.longTermConsequences = '',
    this.scienceBehindIt = '',
    this.couldItHappen = '',
    this.formula,
    this.beginner,
    this.explorer,
    this.deepScience,
    this.keyConcepts = const [],
    this.relatedMovieTitles = const [],
  });

  final String id;
  final String question;
  final String intro;
  final String assumption;
  final List<String> steps;
  final String conclusion;
  final String category;
  final String icon;
  final String hook;
  final String classification;
  final String classificationLevel;
  final String immediateEffect;
  final String firstFewHours;
  final String daysAndWeeksLater;
  final String longTermConsequences;
  final String scienceBehindIt;
  final String couldItHappen;
  final String? formula;
  final String? beginner;
  final String? explorer;
  final String? deepScience;
  final List<String> keyConcepts;
  final List<String> relatedMovieTitles;
}

class Experiment {
  const Experiment({
    required this.id,
    required this.title,
    required this.objective,
    required this.materials,
    required this.procedure,
    required this.explanation,
    required this.observation,
    required this.safety,
    this.category = '',
    this.difficulty = 'Beginner',
    this.icon = '🔬',
    this.formula = '',
    this.relatedMovies = const [],
  });

  final String id;
  final String title;
  final String objective;
  final List<String> materials;
  final List<String> procedure;
  final String explanation;
  final String observation;
  final String safety;
  final String category;
  final String difficulty;
  final String icon;
  final String formula;
  final List<String> relatedMovies;
}

class QuizQuestion {
  const QuizQuestion({
    required this.prompt,
    required this.options,
    required this.answerIndex,
    required this.explanation,
    required this.category,
    required this.difficulty,
    this.movieConnection = '',
  });

  final String prompt;
  final List<String> options;
  final int answerIndex;
  final String explanation;
  final String category;
  final String difficulty;
  final String movieConnection;
}

class ScientistQuizOption {
  const ScientistQuizOption({required this.text, required this.weights});

  final String text;
  final Map<String, double> weights;
}

class ScientistQuizQuestion {
  const ScientistQuizQuestion({
    required this.id,
    required this.category,
    required this.text,
    required this.options,
  });

  final String id;
  final String category;
  final String text;
  final List<ScientistQuizOption> options;
}

class ScientistArchetype {
  const ScientistArchetype({
    required this.id,
    required this.name,
    required this.title,
    required this.icon,
    required this.tagline,
    required this.bio,
    required this.quote,
    required this.vector,
    required this.cinematicCharacter,
    required this.cinematicMovie,
    required this.cinematicDescription,
    required this.recommendedMovieIds,
  });

  final String id;
  final String name;
  final String title;
  final String icon;
  final String tagline;
  final String bio;
  final String quote;
  final Map<String, double> vector;
  final String cinematicCharacter;
  final String cinematicMovie;
  final String cinematicDescription;
  final List<String> recommendedMovieIds;
}

class LabActivity {
  const LabActivity({
    required this.id,
    required this.title,
    required this.icon,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.formula,
    required this.explanation,
    required this.relatedMovies,
    this.sceneFilm,
    this.controls = const [],
    this.presets = const [],
    this.results = const [],
    this.simulationIndex,
  });

  final String id;
  final String title;
  final String icon;
  final String description;
  final String category;
  final String difficulty;
  final String formula;
  final String explanation;
  final List<String> relatedMovies;
  final String? sceneFilm;
  final List<Map<String, dynamic>> controls;
  final List<Map<String, dynamic>> presets;
  final List<Map<String, dynamic>> results;
  final int? simulationIndex;
}
