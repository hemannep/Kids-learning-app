import 'package:flutter/material.dart';

class AppColors {
  // Baby/kid-friendly pastel theme
  static const primary = Color(0xFF5CB8FF);       // Soft sky blue
  static const primaryLight = Color(0xFF9DD5FF);   // Light baby blue
  static const primaryDark = Color(0xFF3A9FE8);    // Deeper sky
  static const secondary = Color(0xFFFFB347);      // Warm orange
  static const secondaryLight = Color(0xFFFFD28A); // Light peach
  static const accent = Color(0xFFFF8FAB);         // Soft pink
  static const accentLight = Color(0xFFFFB8CB);    // Baby pink

  // Activity colors — all soft pastels
  static const mathColor = Color(0xFFFF8FAB);      // Soft pink
  static const missingColor = Color(0xFF7DD3C0);   // Mint green
  static const patternColor = Color(0xFFFFD966);   // Sunny yellow
  static const logicColor = Color(0xFFB8A9E8);     // Lavender
  static const storyColor = Color(0xFFFFB347);     // Peach orange
  static const countingColor = Color(0xFF87CEEB);  // Sky blue
  static const compareColor = Color(0xFFF4A6D7);   // Rose pink
  static const shapesColor = Color(0xFF82E0AA);    // Mint

  // Backgrounds
  static const bgStart = Color(0xFFFFF8F0);   // Warm cream
  static const bgMid = Color(0xFFF0F8FF);     // Alice blue
  static const bgEnd = Color(0xFFFFF0F5);     // Lavender blush

  // Text
  static const textDark = Color(0xFF2D3748);
  static const textMid = Color(0xFF4A5568);
  static const textLight = Color(0xFF718096);
  static const textMuted = Color(0xFFA0AEC0);

  // Status
  static const success = Color(0xFF68D391);
  static const warning = Color(0xFFF6E05E);
  static const error = Color(0xFFFC8181);

  static const cardBg = Colors.white;
  static const borderLight = Color(0xFFE8ECF0);
}

class AppGradients {
  static const background = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.bgStart, AppColors.bgMid, AppColors.bgEnd],
  );

  static const primary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primary, AppColors.primaryLight],
  );

  static const secondary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.secondary, AppColors.secondaryLight],
  );

  static const splash = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF5CB8FF), Color(0xFFFFB347), Color(0xFFFF8FAB)],
  );

  static const warmCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFB347), Color(0xFFFF8FAB)],
  );
}

class ActivityType {
  final String id;
  final String label;
  final String icon;
  final Color color;
  final String desc;

  const ActivityType({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
    required this.desc,
  });
}

class AppConstants {
  static const List<ActivityType> activityTypes = [
    ActivityType(id: 'math', label: 'Math Puzzles', icon: '🧮', color: AppColors.mathColor, desc: 'Addition, subtraction & more'),
    ActivityType(id: 'missing', label: 'Missing Numbers', icon: '🔍', color: AppColors.missingColor, desc: 'Find the hidden number'),
    ActivityType(id: 'pattern', label: 'Number Patterns', icon: '🔢', color: AppColors.patternColor, desc: 'What comes next?'),
    ActivityType(id: 'logic', label: 'Logic Games', icon: '🧩', color: AppColors.logicColor, desc: 'Think and solve'),
    ActivityType(id: 'story', label: 'Story Math', icon: '📖', color: AppColors.storyColor, desc: 'Math in real life'),
    ActivityType(id: 'counting', label: 'Counting Fun', icon: '🐾', color: AppColors.countingColor, desc: 'Count objects & groups'),
    ActivityType(id: 'compare', label: 'Compare Numbers', icon: '⚖️', color: AppColors.compareColor, desc: 'Greater, less or equal'),
    ActivityType(id: 'shapes', label: 'Shapes & Geometry', icon: '🔷', color: AppColors.shapesColor, desc: 'Identify shapes & sides'),
  ];

  static const List<Map<String, dynamic>> achievements = [
    {'id': 'first_game', 'label': 'First Steps', 'icon': '⭐', 'desc': 'Complete your first game', 'threshold': 1},
    {'id': 'ten_games', 'label': 'Explorer', 'icon': '🚀', 'desc': 'Complete 10 games', 'threshold': 10},
    {'id': 'perfect', 'label': 'Perfect Score', 'icon': '🏆', 'desc': 'Get 100% on a game', 'threshold': 1},
    {'id': 'streak_5', 'label': 'On Fire!', 'icon': '🔥', 'desc': '5 correct in a row', 'threshold': 5},
    {'id': 'all_types', 'label': 'Well Rounded', 'icon': '🌈', 'desc': 'Try all activity types', 'threshold': 8},
    {'id': 'fifty_games', 'label': 'Champion', 'icon': '👑', 'desc': 'Complete 50 games', 'threshold': 50},
    {'id': 'hundred_q', 'label': 'Worksheet Hero', 'icon': '📝', 'desc': 'Print 100 questions', 'threshold': 100},
    {'id': 'twenty_five', 'label': 'Rising Star', 'icon': '🌟', 'desc': 'Complete 25 games', 'threshold': 25},
  ];

  static const List<Map<String, dynamic>> ageOptions = [
    {'age': 4, 'emoji': '🐣', 'label': '4 Years', 'color': 0xFFFFB8CB},
    {'age': 5, 'emoji': '🐥', 'label': '5 Years', 'color': 0xFFFFD28A},
    {'age': 6, 'emoji': '🦊', 'label': '6 Years', 'color': 0xFF9DD5FF},
    {'age': 7, 'emoji': '🦁', 'label': '7 Years', 'color': 0xFF7DD3C0},
    {'age': 8, 'emoji': '🐯', 'label': '8 Years', 'color': 0xFFB8A9E8},
    {'age': 9, 'emoji': '🦅', 'label': '9 Years', 'color': 0xFF87CEEB},
  ];

  static const List<Map<String, dynamic>> difficultyOptions = [
    {'id': 'easy', 'label': 'Easy', 'icon': '🌱', 'color': 0xFF68D391, 'desc': 'Simple & fun'},
    {'id': 'medium', 'label': 'Medium', 'icon': '🌟', 'color': 0xFFFFD966, 'desc': 'A little challenge'},
    {'id': 'hard', 'label': 'Hard', 'icon': '🔥', 'color': 0xFFFF8FAB, 'desc': 'Brain workout!'},
  ];

  static const List<int> questionCountOptions = [10, 15, 20, 25, 30, 40, 50, 75, 100];
}
