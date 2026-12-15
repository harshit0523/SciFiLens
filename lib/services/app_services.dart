import 'package:shared_preferences/shared_preferences.dart';

import '../core/material.dart';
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
  static final theme = ThemePreference();
  static final content = ContentRepository();
}

class ThemePreference extends ChangeNotifier {
  static const _key = 'scifilens.theme_mode';
  ThemeMode _mode = ThemeMode.dark;

  ThemeMode get mode => _mode;
  bool get isDark => _mode == ThemeMode.dark;

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_key);
    final next = saved == 'light' ? ThemeMode.light : ThemeMode.dark;
    if (next != _mode) {
      _mode = next;
      notifyListeners();
    }
  }

  Future<void> setDark(bool value) async {
    final next = value ? ThemeMode.dark : ThemeMode.light;
    if (next == _mode) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, value ? 'dark' : 'light');
    _mode = next;
    notifyListeners();
  }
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
