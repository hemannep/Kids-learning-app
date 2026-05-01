import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../utils/constants.dart';
import '../widgets/shared_widgets.dart';
import 'mode_select_screen.dart';

class DifficultyScreen extends StatefulWidget {
  const DifficultyScreen({super.key});

  @override
  State<DifficultyScreen> createState() => _DifficultyScreenState();
}

class _DifficultyScreenState extends State<DifficultyScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerCtrl;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _headerFade = CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut);
    _headerSlide = Tween<Offset>(
            begin: const Offset(0, -0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut));
    _headerCtrl.forward();
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    super.dispose();
  }

  /// Returns a contextual description for difficulty + age + activity.
  String _diffDesc(String diffId, int age, String actId) {
    if (diffId == 'easy') {
      if (age <= 6) return 'Small numbers, single steps';
      if (age <= 8) return 'Numbers up to 20, + and −';
      if (age <= 10) return 'Basic operations, gentle patterns';
      return 'Straightforward problems, no tricks';
    }
    if (diffId == 'medium') {
      if (age <= 6) return 'Numbers up to 10, one challenge step';
      if (age <= 8) return 'Up to 40, intro to × tables';
      if (age <= 10) return 'All 4 operations, multi-step';
      return 'Algebra intro, percentage basics';
    }
    // hard
    if (age <= 6) return 'Numbers to 15, slightly trickier';
    if (age <= 8) return 'Up to 60, full × tables';
    if (age <= 10) return 'Division, patterns, logic chains';
    return 'Squares, fractions, multi-step proofs';
  }

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppProvider>();
    final act = AppConstants.activityTypes
        .firstWhere((a) => a.id == app.selectedActivity);

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            child: Column(
              children: [
                // ── Header ────────────────────────────────────────
                FadeTransition(
                  opacity: _headerFade,
                  child: SlideTransition(
                    position: _headerSlide,
                    child: Column(
                      children: [
                        const Align(
                            alignment: Alignment.centerLeft, child: BackBtn()),
                        const SizedBox(height: 20),
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [
                                AppColors.primary,
                                AppColors.primary.withOpacity(0.75),
                              ]),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.30),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('💪', style: TextStyle(fontSize: 16)),
                                SizedBox(width: 8),
                                Text(
                                  'Pick Difficulty',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Activity + age meta row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _InfoChip(
                              icon: act.icon as String,
                              label: act.label as String,
                              color: act.color as Color,
                            ),
                            const SizedBox(width: 8),
                            _InfoChip(
                              icon: '🎂',
                              label: 'Age ${app.selectedAge}',
                              color: const Color(0xFF6C63FF),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                      ],
                    ),
                  ),
                ),

                // ── Difficulty cards ───────────────────────────────
                ...AppConstants.difficultyOptions.asMap().entries.map((entry) {
                  final i = entry.key;
                  final d = entry.value;
                  final color = Color(d['color'] as int);
                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: Duration(milliseconds: 400 + i * 120),
                    curve: Curves.easeOut,
                    builder: (_, v, child) => Opacity(
                      opacity: v.clamp(0.0, 1.0),
                      child: Transform.scale(
                          scale: (0.88 + 0.12 * v).clamp(0.0, 1.5),
                          child: child),
                    ),
                    child: _DifficultyCard(
                      d: d,
                      color: color,
                      contextDesc: _diffDesc(d['id'] as String, app.selectedAge,
                          app.selectedActivity),
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        app.setDifficulty(d['id'] as String);
                        Navigator.of(context).push(
                          PageRouteBuilder(
                            pageBuilder: (_, a, __) => const ModeSelectScreen(),
                            transitionsBuilder: (_, anim, __, child) =>
                                FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0.04, 0),
                                  end: Offset.zero,
                                ).animate(CurvedAnimation(
                                    parent: anim, curve: Curves.easeOut)),
                                child: child,
                              ),
                            ),
                            transitionDuration:
                                const Duration(milliseconds: 270),
                          ),
                        );
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Difficulty Card
// ─────────────────────────────────────────────────────────────────────────────
class _DifficultyCard extends StatefulWidget {
  final Map<String, dynamic> d;
  final Color color;
  final String contextDesc;
  final VoidCallback onTap;
  const _DifficultyCard({
    required this.d,
    required this.color,
    required this.contextDesc,
    required this.onTap,
  });

  @override
  State<_DifficultyCard> createState() => _DifficultyCardState();
}

class _DifficultyCardState extends State<_DifficultyCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressCtrl;
  late Animation<double> _pressScale;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 110));
    _pressScale = Tween<double>(begin: 1.0, end: 0.96)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _pressCtrl.forward(),
      onTapUp: (_) {
        _pressCtrl.reverse();
        widget.onTap();
      },
      onTapCancel: () => _pressCtrl.reverse(),
      child: AnimatedBuilder(
        animation: _pressScale,
        builder: (_, child) =>
            Transform.scale(scale: _pressScale.value, child: child),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: widget.color.withOpacity(0.22), width: 2),
            boxShadow: [
              BoxShadow(
                  color: widget.color.withOpacity(0.10),
                  blurRadius: 16,
                  offset: const Offset(0, 5)),
            ],
          ),
          child: Row(
            children: [
              // Icon box
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(
                      color: widget.color.withOpacity(0.18), width: 1.5),
                ),
                child: Center(
                  child: Text(widget.d['icon'] as String,
                      style: const TextStyle(fontSize: 32)),
                ),
              ),
              const SizedBox(width: 16),
              // Text
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.d['label'] as String,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: widget.color,
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.d['desc'] as String,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // Contextual hint chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.color.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(7),
                        border:
                            Border.all(color: widget.color.withOpacity(0.15)),
                      ),
                      child: Text(
                        widget.contextDesc,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: widget.color.withOpacity(0.85),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 16, color: widget.color.withOpacity(0.40)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info Chip
// ─────────────────────────────────────────────────────────────────────────────
class _InfoChip extends StatelessWidget {
  final String icon, label;
  final Color color;
  const _InfoChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
