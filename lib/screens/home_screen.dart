import 'package:flutter/material.dart';
import 'package:kids_learning_game_builder/models/question_model.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/progress_provider.dart';
import '../utils/constants.dart';
import 'age_select_screen.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Design tokens  (self-contained, no dependency on AppColors)
// ─────────────────────────────────────────────────────────────────────────────
class _C {
  static const sky = Color(0xFF5CB8FF);
  static const skyDark = Color(0xFF2196C9);
  static const skyLight = Color(0xFFEBF6FF);
  static const purple = Color(0xFFA78BFA);
  static const purpleDark = Color(0xFF6D28D9);
  static const purpleLight = Color(0xFFF5F3FF);
  static const mint = Color(0xFF34D399);
  static const mintDark = Color(0xFF059669);
  static const mintLight = Color(0xFFECFDF5);
  static const sun = Color(0xFFFBBF24);
  static const sunLight = Color(0xFFFFFBEB);
  static const rose = Color(0xFFF472B6);
  static const roseLight = Color(0xFFFDF2F8);
  static const roseDark = Color(0xFFDB2777);
  static const amber = Color(0xFFF59E0B);
  static const amberLight = Color(0xFFFEF3C7);
  static const amberMid = Color(0xFFFCD34D);
  static const amberDark = Color(0xFF92400E);
  static const amberText = Color(0xFFB45309);

  static const successBg = Color(0xFFECFDF5);
  static const success = Color(0xFF059669);
  static const warningBg = Color(0xFFFFFBEB);
  static const warning = Color(0xFFD97706);
  static const errorBg = Color(0xFFFEF2F2);
  static const error = Color(0xFFDC2626);

  static const bg = Color(0xFFF7FAFF);
  static const card = Color(0xFFFFFFFF);
  static const textDark = Color(0xFF1E293B);
  static const textMid = Color(0xFF475569);
  static const textMuted = Color(0xFF94A3B8);
  static const border = Color(0x0D000000);
  static const borderMid = Color(0x14000000);
}

// ─────────────────────────────────────────────────────────────────────────────
//  StreakInfo — computed purely from GameResult history dates
// ─────────────────────────────────────────────────────────────────────────────
class StreakInfo {
  /// Consecutive calendar days (ending today or yesterday) with ≥1 game.
  final int currentStreak;

  /// Which of the 7 days of the current Mon–Sun week had ≥1 game.
  final List<bool> weekDays; // index 0 = Monday, 6 = Sunday

  /// 0-based index in [weekDays] that is today.
  final int todayIndex;

  const StreakInfo({
    required this.currentStreak,
    required this.weekDays,
    required this.todayIndex,
  });

  factory StreakInfo.fromHistory(List<GameResult> history) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Collect unique play dates
    final playedDays = <DateTime>{};
    for (final r in history) {
      playedDays.add(DateTime(r.date.year, r.date.month, r.date.day));
    }

    // ── Current streak ──────────────────────────────────────────────────────
    // If the player has already played today we start counting from today,
    // otherwise we start from yesterday so the streak doesn't break overnight.
    int streak = 0;
    DateTime cursor = playedDays.contains(today)
        ? today
        : today.subtract(const Duration(days: 1));
    while (playedDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    // ── Week dots (Monday … Sunday of the current ISO week) ─────────────────
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final weekDays = List.generate(7, (i) {
      final day = monday.add(Duration(days: i));
      return playedDays.contains(day);
    });
    final todayIndex = today.weekday - 1; // Monday = 0

    return StreakInfo(
      currentStreak: streak,
      weekDays: weekDays,
      todayIndex: todayIndex,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Root scaffold
// ─────────────────────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: IndexedStack(
        index: _tab,
        children: const [
          _HomeBody(),
          AgeSelectScreen(isTabMode: true),
          ProgressScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        current: _tab,
        onTap: (i) => setState(() => _tab = i),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Bottom navigation bar
// ─────────────────────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int current;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.current, required this.onTap});

  static const _items = [
    _NavItem(
        icon: Icons.home_rounded,
        label: 'Home',
        lightBg: _C.skyLight,
        darkText: _C.skyDark),
    _NavItem(
        icon: Icons.games_rounded,
        label: 'Play',
        lightBg: _C.purpleLight,
        darkText: _C.purpleDark),
    _NavItem(
        icon: Icons.bar_chart_rounded,
        label: 'Progress',
        lightBg: _C.mintLight,
        darkText: _C.mintDark),
    _NavItem(
        icon: Icons.person_rounded,
        label: 'Profile',
        lightBg: _C.roseLight,
        darkText: _C.roseDark),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70 + MediaQuery.of(context).padding.bottom,
      decoration: const BoxDecoration(
        color: _C.card,
        border: Border(top: BorderSide(color: _C.borderMid, width: .5)),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
              color: Color(0x0A000000), blurRadius: 16, offset: Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_items.length, (i) {
            final item = _items[i];
            final active = i == current;
            return GestureDetector(
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                padding: EdgeInsets.symmetric(
                    horizontal: active ? 16 : 10, vertical: 8),
                decoration: BoxDecoration(
                  color: active ? item.lightBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(item.icon,
                        size: 22, color: active ? item.darkText : _C.textMuted),
                    if (active) ...[
                      const SizedBox(width: 6),
                      Text(item.label,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: item.darkText)),
                    ],
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final Color lightBg;
  final Color darkText;
  const _NavItem(
      {required this.icon,
      required this.label,
      required this.lightBg,
      required this.darkText});
}

// ─────────────────────────────────────────────────────────────────────────────
//  Home body
// ─────────────────────────────────────────────────────────────────────────────
class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final prog = context.watch<ProgressProvider>();

    // Recomputed every time ProgressProvider notifies (i.e. after every game).
    final streak = StreakInfo.fromHistory(prog.history);

    return Container(
      color: _C.bg,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
          children: [
            _HeroCard(app: app, prog: prog),
            const SizedBox(height: 10),
            _StreakCard(streak: streak),
            const SizedBox(height: 4),
            _SectionLabel('Your stats'),
            const SizedBox(height: 8),
            _StatsRow(prog: prog),
            const SizedBox(height: 4),
            _SectionLabel("Let's learn 🚀"),
            const SizedBox(height: 8),
            _ActionCard(
              emoji: '🎮',
              title: 'Play Learning Games',
              subtitle: 'Interactive puzzles & challenges',
              colors: const [_C.sky, _C.purple],
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AgeSelectScreen())),
            ),
            const SizedBox(height: 10),
            _ActionCard(
              emoji: '🖨️',
              title: 'Print Worksheets',
              subtitle: 'Printable PDFs for offline fun',
              colors: const [_C.mint, _C.sun],
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AgeSelectScreen())),
            ),
            if (prog.history.isNotEmpty) ...[
              const SizedBox(height: 4),
              _SectionLabel('Recent activity'),
              const SizedBox(height: 8),
              ...prog.recentHistory.take(4).map((h) => _RecentItem(entry: h)),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Hero card
// ─────────────────────────────────────────────────────────────────────────────
class _HeroCard extends StatelessWidget {
  final AppProvider app;
  final ProgressProvider prog;
  const _HeroCard({required this.app, required this.prog});

  @override
  Widget build(BuildContext context) {
    final name = app.childName.isEmpty ? 'Little Learner' : app.childName;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_C.sky, _C.purple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
              color: _C.sky.withOpacity(0.30),
              blurRadius: 24,
              offset: const Offset(0, 10)),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
              top: -28, right: -28, child: _Circle(size: 100, opacity: .12)),
          Positioned(
              bottom: -36, left: 40, child: _Circle(size: 80, opacity: .08)),
          Row(children: [
            // Avatar
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.28),
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.white.withOpacity(0.40), width: 2.5),
              ),
              child: Center(
                  child: Text(app.avatarEmoji,
                      style: const TextStyle(fontSize: 27))),
            ),
            const SizedBox(width: 14),
            // Name + sub-text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hello, $name! 👋',
                      style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: Colors.white)),
                  const SizedBox(height: 3),
                  Text(
                    '${prog.totalGames} games played  ·  ${prog.todayGames} today',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withOpacity(0.82)),
                  ),
                ],
              ),
            ),
            // Average score badge
            if (prog.totalGames > 0)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.22),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${prog.averageScore.round()}%',
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Colors.white)),
                    Text('avg score',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.80))),
                  ],
                ),
              ),
          ]),
        ],
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  final double size;
  final double opacity;
  const _Circle({required this.size, required this.opacity});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(opacity), shape: BoxShape.circle),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Streak card  — 100 % real-time, driven by StreakInfo
// ─────────────────────────────────────────────────────────────────────────────
class _StreakCard extends StatelessWidget {
  final StreakInfo streak;
  const _StreakCard({required this.streak});

  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  String get _headline {
    if (streak.currentStreak == 0) return 'No streak yet';
    if (streak.currentStreak == 1) return '1-day streak!';
    return '${streak.currentStreak}-day streak!';
  }

  String get _subtitle {
    if (streak.currentStreak == 0) return 'Play today to start one 🌱';
    if (streak.currentStreak < 3) return 'Good start, keep going!';
    if (streak.currentStreak < 7) return 'Keep it going, superstar ⭐';
    if (streak.currentStreak < 14) return "You're on fire! 🔥";
    return "Unstoppable champion! 👑";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.amberLight, width: 1.5),
      ),
      child: Row(
        children: [
          Text(streak.currentStreak > 0 ? '🔥' : '💤',
              style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          // Headline + subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_headline,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _C.amberDark)),
                const SizedBox(height: 2),
                Text(_subtitle,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _C.amberDark.withOpacity(0.72))),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Day dots
          Row(
            children: List.generate(7, (i) {
              final played = streak.weekDays[i];
              final isToday = i == streak.todayIndex;
              final isFuture = i > streak.todayIndex;

              Color bg;
              Color fg;
              if (isToday && played) {
                // Played today → bright amber with glow
                bg = _C.amber;
                fg = Colors.white;
              } else if (isToday && !played) {
                // Today but not yet played → soft amber outline feel
                bg = _C.amberLight;
                fg = _C.amberText;
              } else if (!isFuture && played) {
                // Past day, played → golden
                bg = _C.amberMid;
                fg = _C.amberDark;
              } else {
                // Future day or past day not played → neutral
                bg = const Color(0xFFF1F5F9);
                fg = _C.textMuted;
              }

              return Container(
                margin: const EdgeInsets.only(left: 4),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(7),
                  boxShadow: (isToday && played)
                      ? [
                          BoxShadow(
                              color: _C.amber.withOpacity(0.40),
                              blurRadius: 6,
                              spreadRadius: 1)
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(_dayLabels[i],
                      style: TextStyle(
                          fontSize: 9, fontWeight: FontWeight.w800, color: fg)),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Stats row
// ─────────────────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  final ProgressProvider prog;
  const _StatsRow({required this.prog});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: _StatCard(
                emoji: '🎮', label: 'Games', value: '${prog.totalGames}')),
        const SizedBox(width: 8),
        Expanded(
            child: _StatCard(
                emoji: '⭐',
                label: 'Correct',
                value: '${prog.totalCorrectAnswers}')),
        const SizedBox(width: 8),
        Expanded(
            child: _StatCard(
                emoji: '🖨️',
                label: 'Printed',
                value: '${prog.totalPrintedQuestions}')),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String emoji;
  final String label;
  final String value;
  const _StatCard(
      {required this.emoji, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border, width: .5),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 6),
          Text(value,
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: _C.textDark)),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: _C.textMuted)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Action card
// ─────────────────────────────────────────────────────────────────────────────
class _ActionCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final VoidCallback onTap;
  const _ActionCard(
      {required this.emoji,
      required this.title,
      required this.subtitle,
      required this.colors,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 24))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.white)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(0.83))),
                ],
              ),
            ),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.22),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Icon(Icons.chevron_right_rounded,
                    color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Recent activity item
// ─────────────────────────────────────────────────────────────────────────────
class _RecentItem extends StatelessWidget {
  final GameResult entry;
  const _RecentItem({required this.entry});

  static const _iconBgs = [
    _C.skyLight,
    _C.mintLight,
    _C.sunLight,
    _C.roseLight,
    _C.purpleLight,
    _C.amberLight,
  ];

  @override
  Widget build(BuildContext context) {
    final actIndex =
        AppConstants.activityTypes.indexWhere((a) => a.id == entry.type);
    final act = actIndex >= 0
        ? AppConstants.activityTypes[actIndex]
        : AppConstants.activityTypes.first;
    final bg = _iconBgs[actIndex.clamp(0, _iconBgs.length - 1)];

    final pct = (entry.percentage as num).round();
    Color badgeBg;
    Color badgeFg;
    if (pct >= 80) {
      badgeBg = _C.successBg;
      badgeFg = _C.success;
    } else if (pct >= 50) {
      badgeBg = _C.warningBg;
      badgeFg = _C.warning;
    } else {
      badgeBg = _C.errorBg;
      badgeFg = _C.error;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border, width: .5),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: bg, borderRadius: BorderRadius.circular(12)),
            child: Center(
                child: Text(act.icon, style: const TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(act.label,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: _C.textDark)),
                const SizedBox(height: 2),
                Text(entry.difficulty,
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _C.textMuted)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
                color: badgeBg, borderRadius: BorderRadius.circular(9)),
            child: Text('${entry.score}/${entry.total}',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800, color: badgeFg)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Section label
// ─────────────────────────────────────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 2, left: 2),
      child: Text(text,
          style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: _C.textMuted,
              letterSpacing: .8)),
    );
  }
}
