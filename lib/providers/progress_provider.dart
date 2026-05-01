import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/question_model.dart';

class ProgressProvider extends ChangeNotifier {
  List<GameResult> _history = [];
  List<String> _earnedAchievements = [];
  bool _maxStreakReached = false;
  int _totalPrintedQuestions = 0;

  List<GameResult> get history => _history;
  List<String> get earnedAchievements => _earnedAchievements;
  int get totalGames => _history.length;
  int get totalPrintedQuestions => _totalPrintedQuestions;

  int get todayGames => _history.where((h) {
    final now = DateTime.now();
    return h.date.year == now.year && h.date.month == now.month && h.date.day == now.day;
  }).length;

  double get averageScore {
    if (_history.isEmpty) return 0;
    return _history.map((h) => h.percentage).reduce((a, b) => a + b) / _history.length;
  }

  int get totalCorrectAnswers => _history.fold(0, (sum, h) => sum + h.score);

  Map<String, int> get activityCounts {
    final counts = <String, int>{};
    for (final h in _history) { counts[h.type] = (counts[h.type] ?? 0) + 1; }
    return counts;
  }

  List<GameResult> get recentHistory {
    final sorted = List<GameResult>.from(_history)..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }

  ProgressProvider() { _loadHistory(); }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('gameHistory');
    _totalPrintedQuestions = prefs.getInt('totalPrintedQuestions') ?? 0;
    if (raw != null) {
      final list = jsonDecode(raw) as List;
      _history = list.map((m) => GameResult.fromMap(m as Map<String, dynamic>)).toList();
      _checkAchievements();
    }
    notifyListeners();
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('gameHistory', jsonEncode(_history.map((h) => h.toMap()).toList()));
    prefs.setInt('totalPrintedQuestions', _totalPrintedQuestions);
  }

  void addResult(GameResult result) {
    _history.add(result);
    _checkAchievements();
    _saveHistory();
    notifyListeners();
  }

  void addPrintedQuestions(int count) {
    _totalPrintedQuestions += count;
    _checkAchievements();
    _saveHistory();
    notifyListeners();
  }

  void markMaxStreak() { _maxStreakReached = true; _checkAchievements(); notifyListeners(); }

  void _checkAchievements() {
    final earned = <String>[];
    if (_history.isNotEmpty) earned.add('first_game');
    if (_history.length >= 10) earned.add('ten_games');
    if (_history.length >= 25) earned.add('twenty_five');
    if (_history.length >= 50) earned.add('fifty_games');
    if (_history.any((h) => h.score == h.total)) earned.add('perfect');
    if (_history.map((h) => h.type).toSet().length >= 8) earned.add('all_types');
    if (_maxStreakReached) earned.add('streak_5');
    if (_totalPrintedQuestions >= 100) earned.add('hundred_q');
    _earnedAchievements = earned;
  }

  Future<void> clearHistory() async {
    _history = []; _earnedAchievements = []; _maxStreakReached = false; _totalPrintedQuestions = 0;
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('gameHistory');
    prefs.remove('totalPrintedQuestions');
    notifyListeners();
  }
}
