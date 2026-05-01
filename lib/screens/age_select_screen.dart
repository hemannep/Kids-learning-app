import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'activity_select_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  Age option data
// ─────────────────────────────────────────────────────────────────────────────
class _AgeOption {
  final int age;
  final String emoji;
  final String label;
  final String sub;
  final Color accent;
  final Color bg;
  final Color border;

  const _AgeOption({
    required this.age,
    required this.emoji,
    required this.label,
    required this.sub,
    required this.accent,
    required this.bg,
    required this.border,
  });
}

const _kAgeOptions = [
  _AgeOption(
    age: 3,
    emoji: '🐣',
    label: '3 – 4 yrs',
    sub: 'Toddler',
    accent: Color(0xFFFF6B35),
    bg: Color(0xFFFFF3EE),
    border: Color(0xFFFFD5C2),
  ),
  _AgeOption(
    age: 5,
    emoji: '⭐',
    label: '5 – 6 yrs',
    sub: 'Preschool',
    accent: Color(0xFF3B82F6),
    bg: Color(0xFFEFF6FF),
    border: Color(0xFFBFDBFE),
  ),
  _AgeOption(
    age: 7,
    emoji: '🚀',
    label: '7 – 8 yrs',
    sub: 'Early school',
    accent: Color(0xFF10B981),
    bg: Color(0xFFECFDF5),
    border: Color(0xFFA7F3D0),
  ),
  _AgeOption(
    age: 9,
    emoji: '🦁',
    label: '9 – 10 yrs',
    sub: 'Middle school',
    accent: Color(0xFF8B5CF6),
    bg: Color(0xFFF5F3FF),
    border: Color(0xFFDDD6FE),
  ),
  _AgeOption(
    age: 11,
    emoji: '🎯',
    label: '11 – 12 yrs',
    sub: 'Tween',
    accent: Color(0xFFEC4899),
    bg: Color(0xFFFDF2F8),
    border: Color(0xFFFBCFE8),
  ),
  _AgeOption(
    age: 13,
    emoji: '🔥',
    label: '13 + yrs',
    sub: 'Teen',
    accent: Color(0xFFF59E0B),
    bg: Color(0xFFFFFBEB),
    border: Color(0xFFFDE68A),
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
//  Screen
// ─────────────────────────────────────────────────────────────────────────────
class AgeSelectScreen extends StatefulWidget {
  final bool isTabMode;
  const AgeSelectScreen({super.key, this.isTabMode = false});

  @override
  State<AgeSelectScreen> createState() => _AgeSelectScreenState();
}

class _AgeSelectScreenState extends State<AgeSelectScreen>
    with TickerProviderStateMixin {
  // Header fade-slide
  late final AnimationController _headerCtrl;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;

  // Per-card stagger
  late final List<AnimationController> _cardCtrls;
  late final List<Animation<double>> _cardScale;
  late final List<Animation<double>> _cardFade;

  @override
  void initState() {
    super.initState();

    // Header animation
    _headerCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 420));
    _headerFade = CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut);
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut));

    // Card animations
    _cardCtrls = List.generate(
        _kAgeOptions.length,
        (i) => AnimationController(
            vsync: this, duration: const Duration(milliseconds: 480)));

    _cardScale = _cardCtrls
        .map((c) => Tween<double>(begin: 0.55, end: 1.0)
            .animate(CurvedAnimation(parent: c, curve: Curves.easeOutBack)))
        .toList();

    _cardFade = _cardCtrls
        .map((c) => Tween<double>(begin: 0.0, end: 1.0)
            .animate(CurvedAnimation(parent: c, curve: Curves.easeOut)))
        .toList();

    _runEntrance();
  }

  void _runEntrance() async {
    _headerCtrl.forward();
    for (int i = 0; i < _cardCtrls.length; i++) {
      await Future.delayed(const Duration(milliseconds: 65));
      if (mounted) _cardCtrls[i].forward();
    }
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    for (final c in _cardCtrls) c.dispose();
    super.dispose();
  }

  void _onAgeTap(int age) {
    context.read<AppProvider>().setSelectedAge(age);
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, a, __) => const ActivitySelectScreen(),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.05, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
            child: child,
          ),
        ),
        transitionDuration: const Duration(milliseconds: 280),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Back button (hidden in tab mode)
              if (!widget.isTabMode) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: _BackButton(),
                ),
                const SizedBox(height: 20),
              ],

              // Header
              FadeTransition(
                opacity: _headerFade,
                child: SlideTransition(
                  position: _headerSlide,
                  child: const _Header(),
                ),
              ),
              const SizedBox(height: 24),

              // 2-column grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.05,
                ),
                itemCount: _kAgeOptions.length,
                itemBuilder: (context, i) {
                  final opt = _kAgeOptions[i];
                  return AnimatedBuilder(
                    animation: _cardCtrls[i],
                    builder: (_, __) => Opacity(
                      opacity: _cardFade[i].value.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: _cardScale[i].value.clamp(0.0, 1.5),
                        child: _AgeCard(
                          option: opt,
                          onTap: () => _onAgeTap(opt.age),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Back button
// ─────────────────────────────────────────────────────────────────────────────
class _BackButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).maybePop(),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 16,
          color: Color(0xFF374151),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Header
// ─────────────────────────────────────────────────────────────────────────────
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Icon bubble
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3EE),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFFFD5C2), width: 2),
          ),
          child: const Center(
            child: Text('🎂', style: TextStyle(fontSize: 30)),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'How old is the learner?',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Color(0xFF111827),
            letterSpacing: -0.5,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          "We'll adjust the difficulty to match",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Age card with press animation
// ─────────────────────────────────────────────────────────────────────────────
class _AgeCard extends StatefulWidget {
  final _AgeOption option;
  final VoidCallback onTap;
  const _AgeCard({required this.option, required this.onTap});

  @override
  State<_AgeCard> createState() => _AgeCardState();
}

class _AgeCardState extends State<_AgeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pressCtrl;
  late final Animation<double> _pressScale;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _pressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 110));
    _pressScale = Tween<double>(begin: 1.0, end: 0.93)
        .animate(CurvedAnimation(parent: _pressCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final opt = widget.option;
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        _pressCtrl.forward();
      },
      onTapUp: (_) {
        _pressCtrl.reverse().then((_) {
          setState(() => _pressed = false);
          widget.onTap();
        });
      },
      onTapCancel: () {
        setState(() => _pressed = false);
        _pressCtrl.reverse();
      },
      child: AnimatedBuilder(
        animation: _pressScale,
        builder: (_, child) =>
            Transform.scale(scale: _pressScale.value, child: child),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          decoration: BoxDecoration(
            color: _pressed ? opt.bg : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: _pressed ? opt.accent : opt.border,
              width: _pressed ? 2.0 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: opt.accent.withOpacity(_pressed ? 0.22 : 0.08),
                blurRadius: _pressed ? 18 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon circle
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: opt.bg,
                  shape: BoxShape.circle,
                  border: Border.all(color: opt.border, width: 1.5),
                ),
                child: Center(
                  child: Text(opt.emoji, style: const TextStyle(fontSize: 26)),
                ),
              ),
              const SizedBox(height: 10),
              // Age label
              Text(
                opt.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: opt.accent,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 3),
              // Sub-label
              Text(
                opt.sub,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF9CA3AF),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
