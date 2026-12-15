// Stores local likes, saved movies, quiz scores, and quiz preferences.
import 'dart:convert'; // JSON and text encoding/decoding for saved data and API messages.

import 'package:shared_preferences/shared_preferences.dart'; // Small local settings and cached values stored on the device.

// SharedPreferences repository for small local values such as likes and quiz history.
class ProgressRepository {
  static const _likesKey = 'liked_concepts';
  static const _savedMoviesKey = 'saved_movies';
  static const _scoresKey = 'quiz_scores';
  static const _quizDifficultyKey = 'quiz_default_difficulty';

  Future<String> quizDifficulty() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_quizDifficultyKey) ?? 'All levels';
  }

  Future<void> setQuizDifficulty(String difficulty) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_quizDifficultyKey, difficulty);
  }

  Future<Set<String>> _readSet(String key) async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getStringList(key) ?? const <String>[]).toSet();
  }

  Future<Set<String>> likedConcepts() => _readSet(_likesKey);

  Future<Set<String>> savedMovies() => _readSet(_savedMoviesKey);

  Future<bool> toggleConceptLike(String id) async => _toggle(_likesKey, id);

  Future<bool> toggleSavedMovie(String id) async =>
      _toggle(_savedMoviesKey, id);

  // Set-based toggle avoids duplicate IDs and returns whether the item is now saved.
  Future<bool> _toggle(String key, String id) async {
    final preferences = await SharedPreferences.getInstance();
    final values = (preferences.getStringList(key) ?? <String>[]).toSet();
    final nowSaved = !values.remove(id);
    if (nowSaved) values.add(id);
    await preferences.setStringList(key, values.toList()..sort());
    return nowSaved;
  }

  Future<String> saveQuizScore({
    required String category,
    required int score,
    required int total,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final history = preferences.getStringList(_scoresKey) ?? <String>[];
    final id = DateTime.now().toUtc().microsecondsSinceEpoch.toString();
    history.insert(
      0,
      jsonEncode({
        'localId': id,
        'cloudId': null,
        'synced': false,
        'category': category,
        'score': score,
        'total': total,
        'completedAt': DateTime.now().toIso8601String(),
      }),
    );
    await preferences.setStringList(_scoresKey, history.take(100).toList());
    return id;
  }

  Future<void> markQuizScoreSynced(String localId, String cloudId) async {
    final preferences = await SharedPreferences.getInstance();
    final history = preferences.getStringList(_scoresKey) ?? <String>[];
    final updated = history.map((entry) {
      final result = jsonDecode(entry) as Map<String, dynamic>;
      if (result['localId'] == localId) {
        result['cloudId'] = cloudId;
        result['synced'] = true;
      }
      return jsonEncode(result);
    }).toList();
    await preferences.setStringList(_scoresKey, updated);
  }

  Future<void> mergeRemoteProgress({
    required Iterable<String> conceptIds,
    required Iterable<String> movieIds,
    required List<Map<String, dynamic>> quizAttempts,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final likes = (preferences.getStringList(_likesKey) ?? <String>[]).toSet();
    likes.addAll(conceptIds);
    final savedMovies =
        (preferences.getStringList(_savedMoviesKey) ?? <String>[]).toSet();
    savedMovies.addAll(movieIds);
    await preferences.setStringList(_likesKey, likes.toList()..sort());
    await preferences.setStringList(
      _savedMoviesKey,
      savedMovies.toList()..sort(),
    );

    final history = preferences.getStringList(_scoresKey) ?? <String>[];
    final local = history
        .map((entry) => jsonDecode(entry) as Map<String, dynamic>)
        .toList();
    final cloudIds = local
        .map((entry) => entry['cloudId'])
        .whereType<String>()
        .toSet();
    for (final attempt in quizAttempts) {
      final id = attempt['id'];
      if (id is String && cloudIds.add(id)) {
        local.insert(0, {
          'localId': 'cloud-$id',
          'cloudId': id,
          'synced': true,
          'category': attempt['category'],
          'score': attempt['score'],
          'total': attempt['total'],
          'completedAt': attempt['completedAt'],
        });
      }
    }
    await preferences.setStringList(
      _scoresKey,
      local.take(100).map((result) => jsonEncode(result)).toList(),
    );
  }

  Future<List<Map<String, dynamic>>> quizHistory() async {
    final preferences = await SharedPreferences.getInstance();
    final entries = preferences.getStringList(_scoresKey) ?? <String>[];
    return entries
        .map((entry) => jsonDecode(entry) as Map<String, dynamic>)
        .toList();
  }
}
