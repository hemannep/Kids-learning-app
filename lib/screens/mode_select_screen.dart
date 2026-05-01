import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/game_provider.dart';
import '../utils/constants.dart';
import '../widgets/shared_widgets.dart';
import 'gameplay_screen.dart';
import 'worksheet_screen.dart';

class ModeSelectScreen extends StatelessWidget {
  const ModeSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return Scaffold(body: GradientBackground(child: SafeArea(child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(children: [
        const Align(alignment: Alignment.centerLeft, child: BackBtn()),
        const SizedBox(height: 16),
        const Text('How to Learn? 🎯', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.textDark), textAlign: TextAlign.center),
        const SizedBox(height: 4),
        const Text('Play on screen or print worksheets', style: TextStyle(fontSize: 14, color: AppColors.textLight), textAlign: TextAlign.center),
        const SizedBox(height: 28),

        // Play
        _BigModeCard(
          icon: '🎮', title: 'Play Interactive Game', desc: 'Answer questions, earn points & track progress',
          gradient: AppGradients.primary,
          onTap: () {
            context.read<GameProvider>().generateGame(app.selectedActivity, app.selectedAge, app.difficulty, count: 10);
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GameplayScreen()));
          },
        ),
        const SizedBox(height: 16),

        // Worksheet with count selector
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: AppGradients.warmCard,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(color: AppColors.secondary.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
          ),
          child: Column(children: [
            const Text('🖨️', style: TextStyle(fontSize: 44)),
            const SizedBox(height: 8),
            const Text('Generate Worksheet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
            const SizedBox(height: 4),
            Text('Printable PDF for offline learning', style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.85))),
            const SizedBox(height: 16),

            // Question count
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(14)),
              child: Column(children: [
                Text('Number of Questions: ${app.worksheetCount}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children:
                  AppConstants.questionCountOptions.map((c) => GestureDetector(
                    onTap: () => app.setWorksheetCount(c),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: app.worksheetCount == c ? Colors.white : Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('$c', style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700,
                        color: app.worksheetCount == c ? AppColors.secondary : Colors.white,
                      )),
                    ),
                  )).toList(),
                ),
              ]),
            ),
            const SizedBox(height: 14),

            GestureDetector(
              onTap: () {
                context.read<GameProvider>().generateWorksheet(app.selectedActivity, app.selectedAge, app.difficulty, count: app.worksheetCount);
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WorksheetScreen()));
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: const Text('Generate & Preview', textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.secondary)),
              ),
            ),
          ]),
        ),
      ]),
    ))));
  }
}

class _BigModeCard extends StatelessWidget {
  final String icon, title, desc;
  final LinearGradient gradient;
  final VoidCallback onTap;
  const _BigModeCard({required this.icon, required this.title, required this.desc, required this.gradient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: Container(
      width: double.infinity, padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: gradient.colors.first.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))]),
      child: Column(children: [
        Text(icon, style: const TextStyle(fontSize: 44)),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
        const SizedBox(height: 4),
        Text(desc, style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.85))),
      ]),
    ));
  }
}
