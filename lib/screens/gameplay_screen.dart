import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:provider/provider.dart';
import '../models/question_model.dart';
import '../providers/app_provider.dart';
import '../providers/game_provider.dart';
import '../providers/progress_provider.dart';
import '../utils/constants.dart';
import 'results_screen.dart';

class GameplayScreen extends StatefulWidget {
  const GameplayScreen({super.key});
  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> with TickerProviderStateMixin {
  late ConfettiController _confetti;
  late AnimationController _shakeCtrl;
  late AnimationController _qCtrl;

  @override
  void initState() {
    super.initState();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    _shakeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _qCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 350))..forward();
  }

  @override
  void dispose() { _confetti.dispose(); _shakeCtrl.dispose(); _qCtrl.dispose(); super.dispose(); }

  void _onAnswer(int answer) {
    final game = context.read<GameProvider>();
    game.answerQuestion(answer);
    if (game.lastCorrect == true) { if (game.streak >= 3) _confetti.play(); }
    else { _shakeCtrl.forward().then((_) => _shakeCtrl.reverse()); }

    Future.delayed(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      final g = context.read<GameProvider>();
      g.nextQuestion();
      if (g.isFinished) {
        final app = context.read<AppProvider>();
        final prog = context.read<ProgressProvider>();
        prog.addResult(GameResult(type: app.selectedActivity, age: app.selectedAge, difficulty: app.difficulty, score: g.score, total: g.questions.length, date: DateTime.now()));
        if (g.maxStreak >= 5) prog.markMaxStreak();
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ResultsScreen()));
      } else { _qCtrl.reset(); _qCtrl.forward(); }
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final q = game.currentQuestion;
    if (q == null) return const SizedBox();
    final act = AppConstants.activityTypes.firstWhere((a) => a.id == q.type, orElse: () => AppConstants.activityTypes.first);

    return Scaffold(body: Stack(children: [
      Container(
        decoration: const BoxDecoration(gradient: AppGradients.background),
        child: SafeArea(child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(children: [
            // Top bar
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              GestureDetector(onTap: () => _quit(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                  child: const Text('✕ Quit', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textLight)),
                ),
              ),
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                  child: Text('⭐ ${game.score}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ),
                if (game.streak >= 3) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                    decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                    child: Text('🔥${game.streak}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.secondary)),
                  ),
                ],
              ]),
            ]),
            const SizedBox(height: 14),

            // Progress
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: game.progress, minHeight: 10, backgroundColor: AppColors.borderLight, valueColor: AlwaysStoppedAnimation(act.color)),
            ),
            const SizedBox(height: 6),
            Text('Question ${game.currentIndex + 1} of ${game.questions.length}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 16),

            // Question
            Expanded(child: Column(children: [
              AnimatedBuilder(
                animation: _shakeCtrl,
                builder: (_, child) {
                  final v = Tween<double>(begin: 0, end: 8).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticIn)).value;
                  return Transform.translate(offset: Offset(v * (_shakeCtrl.status == AnimationStatus.forward ? 1 : -1), 0), child: child);
                },
                child: FadeTransition(
                  opacity: Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _qCtrl, curve: Curves.easeOut)),
                  child: ScaleTransition(
                    scale: Tween<double>(begin: 0.9, end: 1.0).animate(CurvedAnimation(parent: _qCtrl, curve: Curves.easeOutBack)),
                    child: Container(
                      width: double.infinity, padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: Colors.white, borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: act.color.withOpacity(0.2), width: 2),
                        boxShadow: [BoxShadow(color: act.color.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 6))],
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: act.color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                          child: Text('${act.icon} ${act.label}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: act.color)),
                        ),
                        const SizedBox(height: 14),
                        Text(q.questionText, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textDark, height: 1.5)),
                      ]),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Options
              Expanded(child: GridView.count(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.7,
                physics: const NeverScrollableScrollPhysics(),
                children: q.options.asMap().entries.map((e) {
                  final i = e.key; final opt = e.value;
                  return _OptBtn(index: i, value: opt, selected: game.selectedAnswer == opt, correct: opt == q.answer, answered: game.isAnswered,
                    onTap: game.isAnswered ? null : () => _onAnswer(opt));
                }).toList(),
              )),
            ])),
          ]),
        )),
      ),
      Align(alignment: Alignment.topCenter, child: ConfettiWidget(
        confettiController: _confetti, blastDirectionality: BlastDirectionality.explosive, shouldLoop: false, numberOfParticles: 25,
        colors: const [AppColors.mathColor, AppColors.missingColor, AppColors.patternColor, AppColors.logicColor, AppColors.secondary, AppColors.success],
      )),
    ]));
  }

  void _quit(BuildContext ctx) {
    showDialog(context: ctx, builder: (c) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Quit Game? 🤔', style: TextStyle(fontWeight: FontWeight.w800)),
      content: const Text('Your progress will be lost.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(c).pop(), child: const Text('Keep Playing')),
        TextButton(onPressed: () { Navigator.of(c).pop(); Navigator.of(ctx).popUntil((r) => r.isFirst); },
          child: const Text('Quit', style: TextStyle(color: AppColors.error))),
      ],
    ));
  }
}

class _OptBtn extends StatelessWidget {
  final int index, value;
  final bool selected, correct, answered;
  final VoidCallback? onTap;
  const _OptBtn({required this.index, required this.value, required this.selected, required this.correct, required this.answered, this.onTap});

  @override
  Widget build(BuildContext context) {
    Color bg = Colors.white, border = AppColors.borderLight, text = AppColors.textDark;
    double op = 1.0;
    if (answered) {
      if (correct) { bg = const Color(0xFFDCFCE7); border = AppColors.success; text = const Color(0xFF166534); }
      else if (selected) { bg = const Color(0xFFFEE2E2); border = AppColors.error; text = const Color(0xFF991B1B); }
      else { op = 0.35; }
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 280 + index * 70),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(opacity: v.clamp(0.0, 1.0), child: Transform.scale(scale: (0.8 + 0.2 * v).clamp(0.0, 1.5), child: child)),
      child: GestureDetector(onTap: onTap, child: AnimatedOpacity(duration: const Duration(milliseconds: 250), opacity: op,
        child: AnimatedContainer(duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18), border: Border.all(color: border, width: 2.5),
            boxShadow: [BoxShadow(color: border.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 3))]),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(String.fromCharCode(65 + index), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted)),
            const SizedBox(height: 2),
            Text('$value', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: text)),
          ]),
        ),
      )),
    );
  }
}
