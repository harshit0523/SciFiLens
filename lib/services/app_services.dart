// Creates shared services for authentication, content, progress, and user preferences.
import 'package:shared_preferences/shared_preferences.dart'; // Small local settings and cached values stored on the device.

import '../core/material.dart'; // Project barrel file that re-exports the Flutter UI classes used here.
import 'api_client.dart'; // HTTP client used to send account requests to the backend.
import 'auth_service.dart'; // Registration, login, Google authentication, and session handling.
import 'cloud_sync_service.dart'; // Transfers supported account progress between phone and backend.
import 'content_repository.dart'; // Content loader that combines website feeds with local fallback data.
import 'progress_repository.dart'; // Reads and writes saved progress on the phone.

// Static service registry: screens reuse one instance of each app service.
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

// Stores the light/dark choice and notifies widgets so Flutter can redraw.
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

// Stores user choices, such as the default quiz difficulty, and notifies listeners.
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
