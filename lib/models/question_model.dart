class Question {
  final String questionText;
  final int answer;
  final List<int> options;
  final String type;

  const Question({
    required this.questionText,
    required this.answer,
    required this.options,
    required this.type,
  });
}

class GameResult {
  final String type;
  final int age;
  final String difficulty;
  final int score;
  final int total;
  final DateTime date;

  const GameResult({
    required this.type,
    required this.age,
    required this.difficulty,
    required this.score,
    required this.total,
    required this.date,
  });

  double get percentage => total > 0 ? (score / total) * 100 : 0;

  Map<String, dynamic> toMap() => {
    'type': type,
    'age': age,
    'difficulty': difficulty,
    'score': score,
    'total': total,
    'date': date.toIso8601String(),
  };

  factory GameResult.fromMap(Map<String, dynamic> map) => GameResult(
    type: map['type'],
    age: map['age'],
    difficulty: map['difficulty'],
    score: map['score'],
    total: map['total'],
    date: DateTime.parse(map['date']),
  );
}
