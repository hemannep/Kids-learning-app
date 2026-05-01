import 'dart:math';
import '../models/question_model.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// GameGenerator
///
/// Age ranges:  3–4 · 5–6 · 7–8 · 9–10 · 11–12 · 13+
/// Difficulty:  easy · medium · hard
///
/// Every generator method respects BOTH axes. Numbers, vocabulary, operations
/// and question complexity all scale accordingly.
/// ─────────────────────────────────────────────────────────────────────────────
class GameGenerator {
  static final _rng = Random();

  // ── Helpers ────────────────────────────────────────────────────────────────

  static int _rand(int min, int max) {
    if (min >= max) return min;
    return min + _rng.nextInt(max - min + 1);
  }

  static List<T> _shuffled<T>(List<T> list) {
    final a = List<T>.from(list);
    for (int i = a.length - 1; i > 0; i--) {
      final j = _rng.nextInt(i + 1);
      final tmp = a[i];
      a[i] = a[j];
      a[j] = tmp;
    }
    return a;
  }

  /// Builds 4 plausible wrong-answer options around [answer].
  /// Spread is tighter for small numbers so options stay readable.
  static List<int> _makeOptions(int answer, {int spread = 5}) {
    final opts = <int>{answer};
    final s = spread.clamp(2, 20);
    int attempts = 0;
    while (opts.length < 4 && attempts < 40) {
      attempts++;
      final delta = _rand(1, s);
      final sign = _rng.nextBool() ? 1 : -1;
      final candidate = (answer + sign * delta).clamp(0, 9999);
      if (candidate != answer) opts.add(candidate);
    }
    // Safety fill
    int filler = answer + 1;
    while (opts.length < 4) {
      opts.add(filler++);
    }
    return _shuffled(opts.toList()).sublist(0, 4);
  }

  /// Returns numeric bounds [min, max] tuned to age + difficulty.
  static (int, int) _numBounds(int age, String diff) {
    // Base max by age group
    final ageMax = switch (age) {
      <= 4 => 5,
      <= 6 => 10,
      <= 8 => 20,
      <= 10 => 50,
      <= 12 => 100,
      _ => 200,
    };
    // Difficulty multiplier
    final mult = switch (diff) {
      'hard' => 3,
      'medium' => 2,
      _ => 1,
    };
    final hi = (ageMax * mult).clamp(5, 500);
    return (1, hi);
  }

  /// Returns the allowed arithmetic operations for this age + difficulty.
  static List<String> _allowedOps(int age, String diff) {
    if (age <= 4) return ['+'];
    if (age <= 6) return diff == 'easy' ? ['+'] : ['+', '-'];
    if (age <= 8) {
      if (diff == 'easy') return ['+', '-'];
      if (diff == 'medium') return ['+', '-', '×'];
      return ['+', '-', '×'];
    }
    if (age <= 10) {
      if (diff == 'easy') return ['+', '-'];
      if (diff == 'medium') return ['+', '-', '×'];
      return ['+', '-', '×', '÷'];
    }
    // 11+
    if (diff == 'easy') return ['+', '-', '×'];
    if (diff == 'medium') return ['+', '-', '×', '÷'];
    return ['+', '-', '×', '÷', '%', '²'];
  }

  // ── Public entry point ─────────────────────────────────────────────────────

  static List<Question> generateQuestions(
    String type,
    int age,
    String difficulty, {
    int count = 8,
  }) {
    final questions = <Question>[];
    for (int i = 0; i < count; i++) {
      questions.add(_generate(type, age, difficulty));
    }
    return questions;
  }

  static Question _generate(String type, int age, String diff) {
    return switch (type) {
      'math' => _genMath(age, diff),
      'missing' => _genMissing(age, diff),
      'pattern' => _genPattern(age, diff),
      'logic' => _genLogic(age, diff),
      'story' => _genStory(age, diff),
      'counting' => _genCounting(age, diff),
      'compare' => _genCompare(age, diff),
      'shapes' => _genShapes(age, diff),
      _ => _genMath(age, diff),
    };
  }

  // ── Math ──────────────────────────────────────────────────────────────────

  static Question _genMath(int age, String diff) {
    final (lo, hi) = _numBounds(age, diff);
    final ops = _allowedOps(age, diff);
    final op = ops[_rand(0, ops.length - 1)];

    int a, b, ans;

    switch (op) {
      case '+':
        a = _rand(lo, hi);
        b = _rand(lo, hi);
        ans = a + b;

      case '-':
        a = _rand(lo + 1, hi);
        b = _rand(lo, a - 1);
        ans = a - b;

      case '×':
        final tableMax = switch (diff) {
          'hard' => min(hi, 12),
          'medium' => min(hi, 9),
          _ => min(hi, 5),
        };
        a = _rand(2, tableMax);
        b = _rand(2, tableMax);
        ans = a * b;

      case '÷':
        b = _rand(2, min(hi, 12));
        ans = _rand(2, min(hi ~/ b, 12));
        a = b * ans;

      case '%':
        // Percentage of a number — ages 11+
        final pcts = [10, 20, 25, 50];
        final pct = pcts[_rand(0, pcts.length - 1)];
        a = _rand(2, min(hi, 200)) * 10; // round hundred
        ans = (a * pct) ~/ 100;
        return Question(
          questionText: 'What is $pct% of $a?',
          answer: ans,
          options: _makeOptions(ans, spread: max(5, ans ~/ 3)),
          type: 'math',
        );

      case '²':
        // Squares — ages 11+, hard only
        a = _rand(2, min(hi, 15));
        ans = a * a;
        return Question(
          questionText: 'What is $a² (${a} squared)?',
          answer: ans,
          options: _makeOptions(ans, spread: max(8, ans ~/ 4)),
          type: 'math',
        );

      default:
        a = _rand(lo, hi);
        b = _rand(lo, hi);
        ans = a + b;
    }

    return Question(
      questionText: '$a $op $b = ?',
      answer: ans,
      options: _makeOptions(ans, spread: max(3, ans ~/ 4)),
      type: 'math',
    );
  }

  // ── Missing number ─────────────────────────────────────────────────────────

  static Question _genMissing(int age, String diff) {
    final (lo, hi) = _numBounds(age, diff);

    if (age >= 9 && diff != 'easy') {
      // Subtraction missing-number for older kids
      final a = _rand(lo + 2, hi);
      final b = _rand(lo, a - 1);
      final sum = a;
      final pos = _rand(0, 2);
      String q;
      int ans;
      if (pos == 0) {
        q = '__ - $b = ${sum - b}';
        ans = a;
      } else if (pos == 1) {
        q = '$a - __ = ${a - b}';
        ans = b;
      } else {
        q = '$a - $b = __';
        ans = a - b;
      }
      return Question(
        questionText: q,
        answer: ans,
        options: _makeOptions(ans, spread: 5),
        type: 'missing',
      );
    }

    // Addition missing-number
    final a = _rand(lo, hi);
    final b = _rand(lo, hi);
    final sum = a + b;
    final pos = _rand(0, 2);
    String q;
    int ans;
    if (pos == 0) {
      q = '__ + $b = $sum';
      ans = a;
    } else if (pos == 1) {
      q = '$a + __ = $sum';
      ans = b;
    } else {
      q = '$a + $b = __';
      ans = sum;
    }

    return Question(
      questionText: q,
      answer: ans,
      options: _makeOptions(ans, spread: 5),
      type: 'missing',
    );
  }

  // ── Pattern ───────────────────────────────────────────────────────────────

  static Question _genPattern(int age, String diff) {
    if (age >= 9 && diff == 'hard') {
      return _genAdvancedPattern(age);
    }

    // Step size scales with age + difficulty
    final maxStep = switch (diff) {
      'hard' => age <= 6
          ? 3
          : age <= 8
              ? 5
              : 10,
      'medium' => age <= 6
          ? 2
          : age <= 8
              ? 4
              : 7,
      _ => age <= 6 ? 1 : 2,
    };

    // Allow negative (decreasing) patterns for older kids
    final allowNeg = age >= 7;
    final step = _rand(1, maxStep) * (allowNeg && _rng.nextBool() ? -1 : 1);
    final start = step > 0 ? _rand(1, 10) : _rand(10, 30);
    final seq = List.generate(6, (i) => start + step * i);

    // For older/harder: hide two positions
    if (age >= 9 && diff != 'easy') {
      final hideIdx = _rand(1, 4);
      final ans = seq[hideIdx];
      final display = seq
          .asMap()
          .entries
          .map((e) => e.key == hideIdx ? '__' : '${e.value}')
          .join(',  ');
      final stepHint = step > 0 ? '+$step each time' : '$step each time';
      return Question(
        questionText: 'Complete the pattern ($stepHint):\n$display',
        answer: ans,
        options: _makeOptions(ans, spread: maxStep + 2),
        type: 'pattern',
      );
    }

    final hideIdx = _rand(2, 4);
    final ans = seq[hideIdx];
    final display = seq
        .asMap()
        .entries
        .map((e) => e.key == hideIdx ? '__' : '${e.value}')
        .join(',  ');

    return Question(
      questionText: 'Find the missing number:\n$display',
      answer: ans,
      options: _makeOptions(ans, spread: maxStep + 2),
      type: 'pattern',
    );
  }

  static Question _genAdvancedPattern(int age) {
    // Multiply / divide pattern for ages 9+, hard
    final ratio = _rand(2, age >= 11 ? 4 : 3);
    final start = _rand(1, 5);
    final seq = List.generate(5, (i) => start * pow(ratio, i).toInt());
    final hideIdx = _rand(1, 3);
    final ans = seq[hideIdx];
    final display = seq
        .asMap()
        .entries
        .map((e) => e.key == hideIdx ? '__' : '${e.value}')
        .join(',  ');
    return Question(
      questionText: 'Find the missing number (×$ratio pattern):\n$display',
      answer: ans,
      options: _makeOptions(ans, spread: ans ~/ 2 + 3),
      type: 'pattern',
    );
  }

  // ── Logic ─────────────────────────────────────────────────────────────────

  static Question _genLogic(int age, String diff) {
    final (lo, hi) = _numBounds(age, diff);
    final a = _rand(
        max(lo, 2),
        min(
            hi,
            age <= 6
                ? 10
                : age <= 8
                    ? 20
                    : 50));
    final b = _rand(1, max(1, a - 1));

    // Age-appropriate logic templates
    final simpleTemplates = [
      {
        'q':
            'I am a number. Add $b to me and you get ${a + b}.\nWhat number am I?',
        'a': a
      },
      {'q': 'Double me and you get ${a * 2}.\nWhat number am I?', 'a': a},
      {'q': 'I am $b less than ${a + b}.\nWhat number am I?', 'a': a},
      {'q': 'I am between ${a - 1} and ${a + 1}.\nWhat number am I?', 'a': a},
      {'q': 'I come just after ${a - 1}. What number am I?', 'a': a},
    ];

    final advancedTemplates = [
      {
        'q':
            'A number is multiplied by $b to give ${a * b}.\nWhat is the number?',
        'a': a
      },
      {
        'q': 'Halve me and you get ${a ~/ 2}.\nWhat number am I?',
        'a': (a ~/ 2) * 2
      },
      {
        'q': 'I am $b more than half of ${a * 2}.\nWhat number am I?',
        'a': a + b
      },
      {
        'q': 'Triple me and subtract $b to get ${a * 3 - b}.\nWhat am I?',
        'a': a
      },
      {'q': 'I am the square root of ${a * a}.\nWhat number am I?', 'a': a},
    ];

    final teenTemplates = [
      {'q': 'If $a × $b = ${a * b}, what is ${a * b} ÷ $b?', 'a': a},
      {
        'q': 'A number is 3 more than twice $b.\nWhat is the number?',
        'a': 2 * b + 3
      },
      {
        'q':
            'The sum of two consecutive numbers is ${a + a + 1}.\nWhat is the smaller number?',
        'a': a
      },
      {'q': 'I am 25% of ${a * 4}.\nWhat number am I?', 'a': a},
    ];

    List<Map<String, dynamic>> pool;
    if (age <= 6 || diff == 'easy') {
      pool = simpleTemplates;
    } else if (age <= 10 || diff == 'medium') {
      pool = [...simpleTemplates, ...advancedTemplates];
    } else {
      pool = [...advancedTemplates, ...teenTemplates];
    }

    final t = pool[_rand(0, pool.length - 1)];
    final ans = t['a'] as int;
    return Question(
      questionText: t['q'] as String,
      answer: ans,
      options: _makeOptions(ans, spread: max(3, ans ~/ 3)),
      type: 'logic',
    );
  }

  // ── Story problems ─────────────────────────────────────────────────────────

  static Question _genStory(int age, String diff) {
    final (lo, hi) = _numBounds(age, diff);
    final a = _rand(lo, min(hi, age <= 6 ? 10 : 20));
    final b = _rand(lo, min(a, age <= 6 ? 5 : 15));

    final names = [
      'Emma',
      'Sam',
      'Mia',
      'Leo',
      'Ava',
      'Noah',
      'Zoe',
      'Liam',
      'Priya',
      'Omar'
    ];
    final name = names[_rand(0, names.length - 1)];

    // Simple single-step for young learners
    final simpleStories = [
      {
        'q': '$name has $a apples. They pick $b more.\nHow many apples now?',
        'a': a + b
      },
      {
        'q':
            'There are ${a + b} birds on a tree. $b fly away.\nHow many birds left?',
        'a': a
      },
      {
        'q':
            '$name has $a stickers. A friend gives $b more.\nHow many stickers total?',
        'a': a + b
      },
      {
        'q': 'A basket has ${a + b} oranges. You eat $b.\nHow many are left?',
        'a': a
      },
      {
        'q':
            '$a kids are playing. $b more join.\nHow many kids are playing now?',
        'a': a + b
      },
      {
        'q':
            '$name baked ${a + b} cookies and ate $b.\nHow many cookies remain?',
        'a': a
      },
      {
        'q':
            'A garden has $a red flowers and $b yellow flowers.\nHow many flowers total?',
        'a': a + b
      },
    ];

    // Multi-step for older learners
    final advancedStories = [
      {
        'q': '$name earns \$${a * b} a week. How much in $b weeks?',
        'a': a * b * b
      },
      {
        'q':
            'A bookshelf has $a rows with $b books each.\nHow many books total?',
        'a': a * b
      },
      {
        'q':
            '${a + b} students share equally into $b groups.\nHow many per group?',
        'a': (a + b) ~/ b == 0 ? a : (a + b) ~/ b
      },
      {
        'q': '$name runs $a km each day for $b days.\nHow many km total?',
        'a': a * b
      },
      {
        'q': 'A class of ${a + b} split into groups of $b.\nHow many groups?',
        'a': (a + b) ~/ b
      },
    ];

    // Word-problem with percentage/fractions for teens
    final c = _rand(2, 5);
    final teenStories = [
      {
        'q':
            '$name scored ${a * b}% on a test worth $a marks.\nHow many marks did they get?',
        'a': (a * b) ~/ 100 * a
      },
      {
        'q':
            'A shirt costs \$${a * c}. It\'s discounted by $b%.\nWhat is the sale price?',
        'a': a * c - ((a * c * b) ~/ 100)
      },
      {
        'q': '$b friends share \$${a * b} equally.\nHow much does each get?',
        'a': a
      },
      {
        'q':
            'A recipe needs ${a} cups of flour.\n$b batches are needed.\nHow many cups total?',
        'a': a * b
      },
    ];

    List<Map<String, dynamic>> pool;
    if (age <= 6 || diff == 'easy') {
      pool = simpleStories;
    } else if (age <= 10 || diff == 'medium') {
      pool = [...simpleStories, ...advancedStories];
    } else {
      pool = [...advancedStories, ...teenStories];
    }

    final s = pool[_rand(0, pool.length - 1)];
    final ans = (s['a'] as int).abs();
    return Question(
      questionText: s['q'] as String,
      answer: ans,
      options: _makeOptions(ans, spread: max(3, ans ~/ 3)),
      type: 'story',
    );
  }

  // ── Counting ──────────────────────────────────────────────────────────────

  static Question _genCounting(int age, String diff) {
    final (_, hi) = _numBounds(age, diff);
    final maxCount = min(
        hi,
        age <= 4
            ? 5
            : age <= 6
                ? 10
                : age <= 8
                    ? 20
                    : 30);

    final items = [
      'apples',
      'stars',
      'fish',
      'butterflies',
      'balloons',
      'flowers',
      'cats',
      'dogs',
      'hearts',
      'books'
    ];
    final emojis = ['🍎', '⭐', '🐟', '🦋', '🎈', '🌸', '🐱', '🐶', '❤️', '📚'];
    final idx = _rand(0, items.length - 1);
    final count = _rand(2, maxCount);
    final emoji = emojis[idx];

    // For older kids with hard difficulty, group counting
    if (age >= 9 && diff == 'hard') {
      final groupSize = _rand(2, 5);
      final groups = _rand(2, 6);
      final total = groupSize * groups;
      return Question(
        questionText: 'There are $groups groups of $groupSize ${items[idx]}.\n'
            'How many ${items[idx]} in total?\n'
            '${List.generate(groups, (_) => List.generate(groupSize, (_) => emoji).join(' ')).join('  |  ')}',
        answer: total,
        options: _makeOptions(total, spread: groupSize),
        type: 'counting',
      );
    }

    final emojiRow = List.generate(count, (_) => emoji).join(' ');
    return Question(
      questionText: 'Count the ${items[idx]}:\n$emojiRow',
      answer: count,
      options: _makeOptions(count, spread: 3),
      type: 'counting',
    );
  }

  // ── Compare ───────────────────────────────────────────────────────────────

  static Question _genCompare(int age, String diff) {
    final (lo, hi) = _numBounds(age, diff);
    final a = _rand(lo, hi);
    int b;
    do {
      b = _rand(lo, hi);
    } while (b == a);

    // For older kids: compare expressions instead of plain numbers
    if (age >= 9 && diff != 'easy') {
      final c = _rand(2, 5);
      final d = _rand(2, 5);
      final exA = a * c;
      final exB = b + d;
      final bigger = exA > exB ? exA : exB;
      return Question(
        questionText: 'Which is BIGGER?\n$a × $c  or  $b + $d',
        answer: bigger,
        options: _makeOptions(bigger, spread: max(5, bigger ~/ 4)),
        type: 'compare',
      );
    }

    final templates = [
      {'q': 'Which is BIGGER?\n$a  or  $b', 'a': a > b ? a : b},
      {'q': 'Which is SMALLER?\n$a  or  $b', 'a': a < b ? a : b},
    ];
    final t = templates[_rand(0, 1)];
    final ans = t['a'] as int;
    final opts = <int>{ans, a, b};
    while (opts.length < 4) {
      opts.add(_rand(lo, hi + 5));
    }
    return Question(
      questionText: t['q'] as String,
      answer: ans,
      options: _shuffled(opts.toList()).sublist(0, 4),
      type: 'compare',
    );
  }

  // ── Shapes ────────────────────────────────────────────────────────────────

  static Question _genShapes(int age, String diff) {
    // Simple shape facts for young learners
    final simpleShapes = [
      {'name': 'Triangle', 'sides': 3, 'emoji': '🔺', 'corners': 3},
      {'name': 'Square', 'sides': 4, 'emoji': '🟧', 'corners': 4},
      {'name': 'Rectangle', 'sides': 4, 'emoji': '🟩', 'corners': 4},
      {'name': 'Pentagon', 'sides': 5, 'emoji': '⬠', 'corners': 5},
      {'name': 'Hexagon', 'sides': 6, 'emoji': '⬡', 'corners': 6},
    ];

    // 3-D shapes for older / harder
    final advancedShapes = [
      {'name': 'Cube', 'faces': 6, 'edges': 12, 'vertices': 8, 'emoji': '🎲'},
      {'name': 'Sphere', 'faces': 1, 'edges': 0, 'vertices': 0, 'emoji': '🔵'},
      {
        'name': 'Cylinder',
        'faces': 3,
        'edges': 2,
        'vertices': 0,
        'emoji': '🥫'
      },
      {'name': 'Pyramid', 'faces': 5, 'edges': 8, 'vertices': 5, 'emoji': '🔺'},
      {
        'name': 'Rectangular Prism',
        'faces': 6,
        'edges': 12,
        'vertices': 8,
        'emoji': '📦'
      },
    ];

    if (age >= 9 && diff != 'easy') {
      final s = advancedShapes[_rand(0, advancedShapes.length - 1)];
      final qType = _rand(0, 2);
      int ans;
      String q;
      if (qType == 0) {
        ans = s['faces'] as int;
        q = '${s['emoji']} How many faces does a ${s['name']} have?';
      } else if (qType == 1) {
        ans = s['edges'] as int;
        q = '${s['emoji']} How many edges does a ${s['name']} have?';
      } else {
        ans = s['vertices'] as int;
        q = '${s['emoji']} How many vertices (corners) does a ${s['name']} have?';
      }
      return Question(
        questionText: q,
        answer: ans,
        options: _makeOptions(ans, spread: 4),
        type: 'shapes',
      );
    }

    final s = simpleShapes[_rand(0, simpleShapes.length - 1)];
    final qSides = diff == 'easy' || _rng.nextBool();
    final ans = qSides ? s['sides'] as int : s['corners'] as int;
    final q = qSides
        ? '${s['emoji']} How many sides does a ${s['name']} have?'
        : '${s['emoji']} How many corners does a ${s['name']} have?';

    return Question(
      questionText: q,
      answer: ans,
      options: _makeOptions(ans, spread: 3),
      type: 'shapes',
    );
  }
}
