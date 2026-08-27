import 'package:shared_preferences/shared_preferences.dart';

class ScoreService {
  ScoreService._();
  static final ScoreService instance = ScoreService._();

  static const _highScoreKey = 'high_score';

  int _cachedHighScore = 0;
  bool _loaded = false;

  Future<int> getHighScore() async {
    if (_loaded) return _cachedHighScore;
    final prefs = await SharedPreferences.getInstance();
    _cachedHighScore = prefs.getInt(_highScoreKey) ?? 0;
    _loaded = true;
    return _cachedHighScore;
  }

  /// Returns true if this score beat the previous high score.
  Future<bool> submitScore(int score) async {
    final current = await getHighScore();
    if (score > current) {
      _cachedHighScore = score;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_highScoreKey, score);
      return true;
    }
    return false;
  }
}
