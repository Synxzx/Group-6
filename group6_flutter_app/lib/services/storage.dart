import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/question.dart';

/// Storage service for app data persistence using SharedPreferences.
class Storage {
  static const _customKey = 'custom_questions_v1';
  static const _highScoreKey = 'high_score_v1';
  static const _draftKey = 'question_draft_v1';
  static const _quizStateKey = 'quiz_state_v1';

  // Flag to ensure SharedPreferences is initialized
  static SharedPreferences? _prefs;
  static Future<SharedPreferences> get _getPrefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  /// Loads all custom questions from local storage.
  /// Returns an empty list if no questions are saved or if there's an error.
  static Future<List<Question>> loadCustomQuestions() async {
    try {
      final prefs = await _getPrefs;
      final jsonStr = prefs.getString(_customKey);

      if (jsonStr == null || jsonStr.isEmpty) return [];

      final List<dynamic> decoded = jsonDecode(jsonStr);
      return decoded.map((e) => Question.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Saves the list of custom questions to local storage.
  /// Throws an exception if saving fails.
  static Future<void> saveCustomQuestions(List<Question> questions) async {
    try {
      final prefs = await _getPrefs;
      final jsonStr = jsonEncode(questions.map((q) => q.toJson()).toList());
      await prefs.setString(_customKey, jsonStr);
    } catch (e) {
      rethrow;
    }
  }

  /// Loads the current high score from local storage.
  /// Returns 0 if no high score is saved or if there's an error.
  static Future<int> loadHighScore() async {
    try {
      final prefs = await _getPrefs;
      return prefs.getInt(_highScoreKey) ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Saves the high score to local storage.
  /// Throws an exception if saving fails.
  static Future<void> saveHighScore(int score) async {
    try {
      final prefs = await _getPrefs;
      await prefs.setInt(_highScoreKey, score);
    } catch (e) {
      rethrow;
    }
  }

  /// Clears all saved data (custom questions and high score).
  /// Throws an exception if clearing fails.
  static Future<void> saveQuestionDraft(Map<String, dynamic> draft) async {
    try {
      final prefs = await _getPrefs;
      final jsonStr = jsonEncode(draft);
      await prefs.setString(_draftKey, jsonStr);
    } catch (e) {
      // Ignore errors
    }
  }

  static Future<Map<String, dynamic>?> loadQuestionDraft() async {
    try {
      final prefs = await _getPrefs;
      final jsonStr = prefs.getString(_draftKey);
      if (jsonStr == null || jsonStr.isEmpty) return null;
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  static Future<void> clearQuestionDraft() async {
    try {
      final prefs = await _getPrefs;
      await prefs.remove(_draftKey);
    } catch (e) {
      // Ignore errors
    }
  }

  static Future<void> saveQuizState(Map<String, dynamic> quizState) async {
    try {
      final prefs = await _getPrefs;
      final jsonStr = jsonEncode(quizState);
      await prefs.setString(_quizStateKey, jsonStr);
    } catch (e) {
      // Ignore errors for quiz state
    }
  }

  static Future<Map<String, dynamic>?> loadQuizState() async {
    try {
      final prefs = await _getPrefs;
      final jsonStr = prefs.getString(_quizStateKey);

      if (jsonStr == null || jsonStr.isEmpty) return null;

      final quizState = jsonDecode(jsonStr) as Map<String, dynamic>;

      // Check if quiz state is recent (within 24 hours)
      final timestamp = quizState['timestamp'] as int?;
      if (timestamp != null) {
        final age = DateTime.now().millisecondsSinceEpoch - timestamp;
        if (age > 24 * 60 * 60 * 1000) {
          await clearQuizState();
          return null;
        }
      }

      return quizState;
    } catch (e) {
      return null;
    }
  }

  static Future<void> clearQuizState() async {
    try {
      final prefs = await _getPrefs;
      await prefs.remove(_quizStateKey);
    } catch (e) {
      // Ignore errors
    }
  }

  static Future<void> clearAll() async {
    try {
      final prefs = await _getPrefs;
      await prefs.remove(_customKey);
      await prefs.remove(_highScoreKey);
      await prefs.remove(_draftKey);
      await prefs.remove(_quizStateKey);
    } catch (e) {
      rethrow;
    }
  }
}
