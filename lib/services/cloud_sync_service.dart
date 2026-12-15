import 'api_client.dart'; // HTTP client used to send account requests to the backend.
import 'progress_repository.dart'; // Reads and writes saved progress on the phone.

class CloudSyncService {
  CloudSyncService(this._api);

  final ApiClient _api;

  Future<void> setConceptLiked(String conceptId, bool liked) async {
    if (liked) {
      await _api.post('/v1/profile/likes', body: {'conceptId': conceptId});
    } else {
      await _api.delete('/v1/profile/likes/$conceptId');
    }
  }

  Future<void> setMovieSaved(String movieId, bool saved) async {
    if (saved) {
      await _api.post('/v1/profile/saved-movies', body: {'movieId': movieId});
    } else {
      await _api.delete('/v1/profile/saved-movies/$movieId');
    }
  }

  Future<String> saveQuizAttempt({
    required String category,
    required int score,
    required int total,
  }) async {
    final result = await _api.post(
      '/v1/quiz-attempts',
      body: {'category': category, 'score': score, 'total': total},
    );
    final id = result['id'];
    if (id is! String) {
      throw const ApiException(
        'Account service response is missing quiz result ID.',
      );
    }
    return id;
  }

  Future<void> syncProgress(ProgressRepository progress) async {
    final profile = await _api.get('/v1/profile');
    final quizResponse = await _api.get('/v1/quiz-attempts');
    final conceptIds = profile['likedConceptIds'];
    final movieIds = profile['savedMovieIds'];
    final attempts = quizResponse['attempts'];
    if (conceptIds is! List || movieIds is! List || attempts is! List) {
      throw const ApiException(
        'Account service returned invalid progress data.',
      );
    }

    final remoteConcepts = conceptIds.whereType<String>().toSet();
    final remoteMovies = movieIds.whereType<String>().toSet();
    for (final id in await progress.likedConcepts()) {
      if (!remoteConcepts.contains(id)) {
        await setConceptLiked(id, true);
      }
    }
    for (final id in await progress.savedMovies()) {
      if (!remoteMovies.contains(id)) {
        await setMovieSaved(id, true);
      }
    }

    for (final result in await progress.quizHistory()) {
      if (result['synced'] == true) continue;
      final cloudId = await saveQuizAttempt(
        category: result['category'] as String,
        score: result['score'] as int,
        total: result['total'] as int,
      );
      final localId = result['localId'];
      if (localId is String) {
        await progress.markQuizScoreSynced(localId, cloudId);
      }
    }

    await progress.mergeRemoteProgress(
      conceptIds: remoteConcepts,
      movieIds: remoteMovies,
      quizAttempts: attempts.whereType<Map<String, dynamic>>().toList(),
    );
  }
}
