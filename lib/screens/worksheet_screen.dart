import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/game_provider.dart';
import '../providers/progress_provider.dart';
import '../utils/constants.dart';
import '../utils/pdf_generator.dart';
import '../widgets/shared_widgets.dart';

class WorksheetScreen extends StatefulWidget {
  const WorksheetScreen({super.key});

  @override
  State<WorksheetScreen> createState() => _WorksheetScreenState();
}

class _WorksheetScreenState extends State<WorksheetScreen>
    with TickerProviderStateMixin {
  late AnimationController _headerCtrl;
  late AnimationController _listCtrl;
  late Animation<double> _headerFade;
  late Animation<Offset> _headerSlide;
  late Animation<double> _listFade;
  late Animation<Offset> _listSlide;

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _listCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));

    _headerFade = CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut);
    _headerSlide = Tween<Offset>(
            begin: const Offset(0, -0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut));

    _listFade = CurvedAnimation(parent: _listCtrl, curve: Curves.easeOut);
    _listSlide = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _listCtrl, curve: Curves.easeOut));

    _headerCtrl.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _listCtrl.forward();
    });
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    _listCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final app = context.read<AppProvider>();
    final prog = context.read<ProgressProvider>();
    final act = AppConstants.activityTypes.firstWhere(
      (a) => a.id == app.selectedActivity,
      orElse: () => AppConstants.activityTypes.first,
    );

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ──────────────────────────────────────────
              FadeTransition(
                opacity: _headerFade,
                child: SlideTransition(
                  position: _headerSlide,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const BackBtn(),
                        const SizedBox(height: 16),

                        // Title row
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 9),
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
                                Text('📝', style: TextStyle(fontSize: 16)),
                                SizedBox(width: 8),
                                Text(
                                  'Worksheet Preview',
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
                        const SizedBox(height: 14),

                        // Meta chips row
                        Row(
                          children: [
                            _MetaChip(
                              icon: act.icon,
                              label: act.label,
                              color: act.color,
                            ),
                            const SizedBox(width: 8),
                            _MetaChip(
                              icon: '🎂',
                              label: 'Age ${app.selectedAge}',
                              color: const Color(0xFF6C63FF),
                            ),
                            const SizedBox(width: 8),
                            _MetaChip(
                              icon: '⚡',
                              label: app.difficulty,
                              color: const Color(0xFFFF6B35),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.primary.withOpacity(0.15),
                                ),
                              ),
                              child: Text(
                                '${game.questions.length} Qs',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),

              // ── Questions list ───────────────────────────────────
              Expanded(
                child: FadeTransition(
                  opacity: _listFade,
                  child: SlideTransition(
                    position: _listSlide,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: ListView.separated(
                          physics: const ClampingScrollPhysics(),
                          padding: const EdgeInsets.all(18),
                          itemCount: game.questions.length,
                          separatorBuilder: (_, __) => Container(
                            margin: const EdgeInsets.symmetric(vertical: 14),
                            height: 1,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [
                                Colors.transparent,
                                Colors.grey.shade100,
                                Colors.transparent,
                              ]),
                            ),
                          ),
                          itemBuilder: (context, i) {
                            final q = game.questions[i];
                            return _QuestionTile(
                              index: i,
                              question: q,
                              actColor: act.color,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // ── Action buttons ───────────────────────────────────
              FadeTransition(
                opacity: _listFade,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                  child: Column(
                    children: [
                      // Print / Save
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          prog.addPrintedQuestions(game.questions.length);
                          WorksheetPdfGenerator.generateAndPrint(
                            questions: game.questions,
                            childName: app.childName,
                            age: app.selectedAge,
                            activityId: app.selectedActivity,
                            difficulty: app.difficulty,
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.primary.withOpacity(0.80),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.30),
                                blurRadius: 16,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('🖨️', style: TextStyle(fontSize: 18)),
                              SizedBox(width: 8),
                              Text(
                                'Print / Save as PDF',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // New Questions + Home
                      Row(
                        children: [
                          Expanded(
                            child: _SecondaryBtn(
                              icon: '🔄',
                              label: 'New Questions',
                              onTap: () {
                                HapticFeedback.selectionClick();
                                game.generateWorksheet(
                                  app.selectedActivity,
                                  app.selectedAge,
                                  app.difficulty,
                                  count: app.worksheetCount,
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _SecondaryBtn(
                              icon: '🏠',
                              label: 'Home',
                              onTap: () => Navigator.of(context)
                                  .popUntil((r) => r.isFirst),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Meta Chip
// ─────────────────────────────────────────────────────────────────────────────
class _MetaChip extends StatelessWidget {
  final String icon, label;
  final Color color;
  const _MetaChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: color.withOpacity(0.18), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(icon, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Question Tile
// ─────────────────────────────────────────────────────────────────────────────
class _QuestionTile extends StatelessWidget {
  final int index;
  final dynamic question;
  final Color actColor;
  const _QuestionTile(
      {required this.index, required this.question, required this.actColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Question number + text
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
                  AppColors.primary,
                  AppColors.primary.withOpacity(0.75),
                ]),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.25),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                question.questionText,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Options
        Wrap(
          spacing: 8,
          runSpacing: 7,
          children: (question.options as List).asMap().entries.map((e) {
            final letter = String.fromCharCode(65 + e.key);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: actColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: actColor.withOpacity(0.18),
                  width: 1.2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: actColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Center(
                      child: Text(
                        letter,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: actColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    e.value.toString(),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: actColor.withOpacity(0.85),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Secondary Button
// ─────────────────────────────────────────────────────────────────────────────
class _SecondaryBtn extends StatelessWidget {
  final String icon, label;
  final VoidCallback onTap;
  const _SecondaryBtn(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderLight, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 15)),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textMid,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
