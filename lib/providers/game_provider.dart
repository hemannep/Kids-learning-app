import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../utils/game_generator.dart';

class GameProvider extends ChangeNotifier {
  List<Question> _questions = [];
  int _currentIndex = 0;
  int _score = 0;
  int _streak = 0;
  int _maxStreak = 0;
  int? _selectedAnswer;
  bool? _lastCorrect;
  bool _isAnswered = false;

  List<Question> get questions => _questions;
  int get currentIndex => _currentIndex;
  int get score => _score;
  int get streak => _streak;
  int get maxStreak => _maxStreak;
  int? get selectedAnswer => _selectedAnswer;
  bool? get lastCorrect => _lastCorrect;
  bool get isAnswered => _isAnswered;
  bool get isFinished => _currentIndex >= _questions.length;
  Question? get currentQuestion => _currentIndex < _questions.length ? _questions[_currentIndex] : null;
  double get progress => _questions.isEmpty ? 0 : _currentIndex / _questions.length;
  double get scorePercentage => _questions.isEmpty ? 0 : (_score / _questions.length) * 100;

  void generateGame(String type, int age, String difficulty, {int count = 10}) {
    _questions = GameGenerator.generateQuestions(type, age, difficulty, count: count);
    _currentIndex = 0; _score = 0; _streak = 0; _maxStreak = 0;
    _selectedAnswer = null; _lastCorrect = null; _isAnswered = false;
    notifyListeners();
  }

  void generateWorksheet(String type, int age, String difficulty, {int count = 20}) {
    _questions = GameGenerator.generateQuestions(type, age, difficulty, count: count);
    notifyListeners();
  }

  void answerQuestion(int answer) {
    if (_isAnswered || currentQuestion == null) return;
    _isAnswered = true;
    _selectedAnswer = answer;
    final correct = answer == currentQuestion!.answer;
    _lastCorrect = correct;
    if (correct) { _score++; _streak++; if (_streak > _maxStreak) _maxStreak = _streak; }
    else { _streak = 0; }
    notifyListeners();
  }

  void nextQuestion() {
    _currentIndex++;
    _selectedAnswer = null; _lastCorrect = null; _isAnswered = false;
    notifyListeners();
  }

  void resetGame() {
    _questions = []; _currentIndex = 0; _score = 0; _streak = 0; _maxStreak = 0;
    _selectedAnswer = null; _lastCorrect = null; _isAnswered = false;
    notifyListeners();
  }
}
