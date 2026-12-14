import 'package:flutter/foundation.dart';

import 'api_client.dart';
import 'auth_service.dart';
import 'cloud_sync_service.dart';
import 'content_repository.dart';
import 'progress_repository.dart';

class AppServices {
  AppServices._();

  static final api = ApiClient();
  static final auth = AuthService(api);
  static final cloud = CloudSyncService(api);
  static final progress = ProgressRepository();
  static final preferences = UserPreferences(progress);
  static final content = ContentRepository();
}

class UserPreferences extends ChangeNotifier {
  UserPreferences(this._progress);

  final ProgressRepository _progress;
  String _quizDifficulty = 'All levels';

  String get quizDifficulty => _quizDifficulty;

  Future<void> load() async {
    final stored = await _progress.quizDifficulty();
    if (_quizDifficulty != stored) {
      _quizDifficulty = stored;
      notifyListeners();
    }
  }

  Future<void> setQuizDifficulty(String difficulty) async {
    final previous = _quizDifficulty;
    if (previous == difficulty) return;
    await _progress.setQuizDifficulty(difficulty);
    _quizDifficulty = difficulty;
    notifyListeners();
  }
}
