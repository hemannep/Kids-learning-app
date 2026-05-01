import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/game_provider.dart';
import '../utils/constants.dart';
import 'gameplay_screen.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});
  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> with SingleTickerProviderStateMixin {
  late ConfettiController _confetti;
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 3));
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..forward();
    final game = context.read<GameProvider>();
    if (game.scorePercentage >= 80) {
      Future.delayed(const Duration(milliseconds: 400), () { if (mounted) _confetti.play(); });
    }
  }

  @override
  void dispose() { _confetti.dispose(); _anim.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final game = context.read<GameProvider>();
    final app = context.read<AppProvider>();
    final pct = game.scorePercentage.round();
    final act = AppConstants.activityTypes.firstWhere((a) => a.id == app.selectedActivity, orElse: () => AppConstants.activityTypes.first);

    String emoji, message;
    if (pct >= 90) { emoji = '🏆'; message = "Amazing! You're a superstar!"; }
    else if (pct >= 70) { emoji = '🌟'; message = 'Great job! Keep it up!'; }
    else if (pct >= 50) { emoji = '💪'; message = 'Good effort! Practice more!'; }
    else { emoji = '🌱'; message = "Keep learning, you'll get there!"; }

    final isGood = pct >= 70;
    final scoreColor = isGood ? AppColors.success : AppColors.warning;

    return Scaffold(body: Stack(children: [
      Container(
        decoration: const BoxDecoration(gradient: AppGradients.background),
        child: SafeArea(child: FadeTransition(
          opacity: CurvedAnimation(parent: _anim, curve: Curves.easeOut),
          child: Center(child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              // Bouncing emoji
              _Bounce(child: Text(emoji, style: const TextStyle(fontSize: 72))),
              const SizedBox(height: 16),
              Text(message, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.textDark), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              Text('${act.icon} ${act.label} completed', style: const TextStyle(fontSize: 15, color: AppColors.textLight)),
              const SizedBox(height: 28),

              // Score circle
              ScaleTransition(
                scale: Tween<double>(begin: 0.5, end: 1.0).animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutBack)),
                child: Container(
                  width: 140, height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: isGood ? [const Color(0xFFDCFCE7), const Color(0xFFBBF7D0)] : [const Color(0xFFFEF3C7), const Color(0xFFFDE68A)]),
                    border: Border.all(color: scoreColor, width: 4),
                    boxShadow: [BoxShadow(color: scoreColor.withOpacity(0.25), blurRadius: 30, offset: const Offset(0, 8))],
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('$pct%', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: isGood ? const Color(0xFF166534) : const Color(0xFF92400E))),
                    Text('${game.score}/${game.questions.length}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: isGood ? const Color(0xFF15803D) : const Color(0xFFB45309))),
                  ]),
                ),
              ),
              const SizedBox(height: 14),

              // Stats row
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _MiniChip(label: '${game.maxStreak} streak', icon: '🔥'),
                const SizedBox(width: 10),
                _MiniChip(label: '${game.questions.length} questions', icon: '📝'),
              ]),
              const SizedBox(height: 28),

              // Buttons
              SizedBox(width: 300, child: Column(children: [
                _Btn(label: '🔄 Play Again', gradient: AppGradients.primary, textColor: Colors.white,
                  onTap: () {
                    game.generateGame(app.selectedActivity, app.selectedAge, app.difficulty, count: 10);
                    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const GameplayScreen()));
                  }),
                const SizedBox(height: 12),
                _Btn(label: '📋 Choose Another Activity', bordered: true,
                  onTap: () => Navigator.of(context).popUntil((r) => r.isFirst)),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                  child: const Text('🏠 Back to Home', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
                ),
              ])),
            ]),
          )),
        )),
      ),
      Align(alignment: Alignment.topCenter, child: ConfettiWidget(
        confettiController: _confetti, blastDirectionality: BlastDirectionality.explosive, shouldLoop: false, numberOfParticles: 30,
        colors: const [AppColors.mathColor, AppColors.missingColor, AppColors.patternColor, AppColors.logicColor, AppColors.secondary],
      )),
    ]));
  }
}

class _MiniChip extends StatelessWidget {
  final String label, icon;
  const _MiniChip({required this.label, required this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 6)]),
      child: Text('$icon $label', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMid)),
    );
  }
}

class _Btn extends StatelessWidget {
  final String label;
  final LinearGradient? gradient;
  final Color? textColor;
  final bool bordered;
  final VoidCallback onTap;
  const _Btn({required this.label, this.gradient, this.textColor, this.bordered = false, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: Container(
      width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        gradient: bordered ? null : gradient, color: bordered ? Colors.white : null,
        borderRadius: BorderRadius.circular(16),
        border: bordered ? Border.all(color: AppColors.borderLight, width: 2) : null,
        boxShadow: gradient != null ? [BoxShadow(color: gradient!.colors.first.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 4))] : null,
      ),
      child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: textColor ?? AppColors.textMid)),
    ));
  }
}

class _Bounce extends StatefulWidget {
  final Widget child;
  const _Bounce({required this.child});
  @override
  State<_Bounce> createState() => _BounceState();
}

class _BounceState extends State<_Bounce> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() { super.initState(); _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(reverse: true); }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(animation: _c,
      builder: (_, child) => Transform.translate(offset: Offset(0, -12 * _c.value), child: child),
      child: widget.child,
    );
  }
}
