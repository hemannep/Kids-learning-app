import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../providers/progress_provider.dart';
import '../utils/constants.dart';
import '../widgets/shared_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late TextEditingController _nameCtrl;
  late AnimationController _headerController;
  late AnimationController _cardController;
  late Animation<double> _headerFade;
  late Animation<Offset> _cardSlide;

  final List<Map<String, dynamic>> _avatarGroups = [
    {
      'label': '👶 Kids',
      'emojis': [
        '🧒',
        '👦',
        '👧',
        '🧒🏻',
        '👦🏻',
        '👧🏻',
        '🧒🏽',
        '👦🏽',
        '👧🏽',
        '🧒🏾',
        '👦🏾',
        '👧🏾',
        '🧒🏿',
        '👦🏿',
        '👧🏿'
      ],
    },
    {
      'label': '🦸 Heroes',
      'emojis': [
        '🦸',
        '🦸‍♂️',
        '🦸‍♀️',
        '🦹',
        '🧙',
        '🧙‍♂️',
        '🧙‍♀️',
        '🧝',
        '🧝‍♀️',
        '🧚',
        '🧚‍♀️',
        '🧜‍♀️',
        '🧛',
        '🤴',
        '👸'
      ],
    },
    {
      'label': '🐾 Animals',
      'emojis': [
        '🐱',
        '🐶',
        '🦊',
        '🐼',
        '🦄',
        '🐯',
        '🐸',
        '🐵',
        '🐨',
        '🦁',
        '🐻',
        '🐺',
        '🦋',
        '🐙',
        '🦖',
        '🦕',
        '🐲',
        '🦅',
        '🐬',
        '🦓'
      ],
    },
    {
      'label': '🎭 Fun',
      'emojis': [
        '🤖',
        '👾',
        '🎃',
        '🤡',
        '👻',
        '🦝',
        '🐲',
        '🧸',
        '🎅',
        '🤠',
        '🥷',
        '🧑‍🚀',
        '🧑‍🎨',
        '🧑‍🔬',
        '🧑‍🎓'
      ],
    },
  ];

  int _selectedGroupIndex = 0;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(
      text: context.read<AppProvider>().childName,
    );
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _headerFade = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOut));

    _headerController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _cardController.forward();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _headerController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final prog = context.watch<ProgressProvider>();

    return GradientBackground(
      child: SafeArea(
        child: CustomScrollView(
          // ── Smooth, controlled physics ──────────────────────────
          physics: const ClampingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: FadeTransition(
                  opacity: _headerFade,
                  child: Column(
                    children: [
                      // ── Header ──────────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.primary.withOpacity(0.75),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.35),
                                  blurRadius: 14,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('🌟', style: TextStyle(fontSize: 18)),
                                SizedBox(width: 8),
                                Text(
                                  'My Profile',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),

                      // ── Profile Hero Card ────────────────────────────
                      SlideTransition(
                        position: _cardSlide,
                        child: FadeTransition(
                          opacity: _cardController,
                          child: _ProfileHeroCard(app: app, prog: prog),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Section Cards ────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _AnimatedSection(
                    delay: 100,
                    title: '🎭 Choose Your Avatar',
                    child: _AvatarPicker(
                      avatarGroups: _avatarGroups,
                      selectedGroupIndex: _selectedGroupIndex,
                      currentAvatar: app.avatarEmoji,
                      onGroupChange: (i) =>
                          setState(() => _selectedGroupIndex = i),
                      onAvatarSelect: (e) {
                        HapticFeedback.selectionClick();
                        app.setAvatarEmoji(e);
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  _AnimatedSection(
                    delay: 180,
                    title: '✏️ Your Name',
                    child: _NameEditor(
                      controller: _nameCtrl,
                      onSave: () {
                        app.setChildName(_nameCtrl.text.trim());
                        HapticFeedback.mediumImpact();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Row(
                              children: [
                                Text('✨', style: TextStyle(fontSize: 18)),
                                SizedBox(width: 8),
                                Text(
                                  'Name saved!',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            margin: const EdgeInsets.all(16),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  _AnimatedSection(
                    delay: 260,
                    title: '📊 My Stats',
                    child: _StatsGrid(prog: prog),
                  ),
                  const SizedBox(height: 14),
                  _AnimatedSection(
                    delay: 340,
                    title: '🗑️ Data',
                    child: _DataManagement(
                      prog: prog,
                      context: context,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _AnimatedSection(
                    delay: 420,
                    title: '💜 About',
                    child: _AboutCard(),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Profile Hero Card
// ─────────────────────────────────────────────────────────────────────────────
class _ProfileHeroCard extends StatelessWidget {
  final dynamic app;
  final dynamic prog;

  const _ProfileHeroCard({required this.app, required this.prog});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            AppColors.primaryLight.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.9),
            blurRadius: 1,
            offset: const Offset(0, -1),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withOpacity(0.08),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.15),
                    width: 2,
                  ),
                ),
              ),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.primaryLight.withOpacity(0.3),
                      AppColors.primaryLight.withOpacity(0.1),
                    ],
                  ),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.25),
                    width: 2.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    app.avatarEmoji,
                    style: const TextStyle(fontSize: 46),
                  ),
                ),
              ),
              Positioned(
                bottom: 4,
                right: 4,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text('⭐', style: TextStyle(fontSize: 12)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            app.childName.isEmpty ? 'Little Learner' : app.childName,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.textDark,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '🎮 ${prog.totalGames} games  •  🏆 ${prog.averageScore.round()}% avg  •  🏅 ${prog.earnedAchievements.length} badges',
              style: TextStyle(
                fontSize: 11.5,
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Avatar Picker
// ─────────────────────────────────────────────────────────────────────────────
class _AvatarPicker extends StatelessWidget {
  final List<Map<String, dynamic>> avatarGroups;
  final int selectedGroupIndex;
  final String currentAvatar;
  final ValueChanged<int> onGroupChange;
  final ValueChanged<String> onAvatarSelect;

  const _AvatarPicker({
    required this.avatarGroups,
    required this.selectedGroupIndex,
    required this.currentAvatar,
    required this.onGroupChange,
    required this.onAvatarSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          // ── Smooth horizontal tab scrolling ──────────────────────
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(
            decelerationRate: ScrollDecelerationRate.fast,
          ),
          child: Row(
            children: List.generate(avatarGroups.length, (i) {
              final selected = i == selectedGroupIndex;
              return GestureDetector(
                onTap: () => onGroupChange(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary
                        : AppColors.primary.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    avatarGroups[i]['label']!,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppColors.primary,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.center,
          child: Wrap(
            alignment: WrapAlignment.center,
            runAlignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children:
                (avatarGroups[selectedGroupIndex]['emojis'] as List<String>)
                    .map((e) {
              final isSelected = currentAvatar == e;
              return GestureDetector(
                onTap: () => onAvatarSelect(e),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.14)
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.borderLight,
                      width: isSelected ? 2.5 : 1,
                    ),
                  ),
                  child: Center(
                    child: Text(e, style: const TextStyle(fontSize: 26)),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Name Editor
// ─────────────────────────────────────────────────────────────────────────────
class _NameEditor extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSave;

  const _NameEditor({required this.controller, required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
            decoration: InputDecoration(
              hintText: 'Enter your name...',
              hintStyle: TextStyle(
                color: AppColors.textLight.withOpacity(0.6),
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('✏️', style: TextStyle(fontSize: 18)),
              ),
              filled: true,
              fillColor: AppColors.primary.withOpacity(0.04),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.borderLight),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: AppColors.borderLight,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: onSave,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Text(
              'Save',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Stats Grid
// ─────────────────────────────────────────────────────────────────────────────
class _StatsGrid extends StatelessWidget {
  final dynamic prog;

  const _StatsGrid({required this.prog});

  int _getStreak() {
    try {
      final streak = prog.currentStreak;
      if (streak == null) return 0;
      return streak as int;
    } catch (_) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': '🎮', 'value': '${prog.totalGames}', 'label': 'Games Played'},
      {
        'icon': '🎯',
        'value': '${prog.averageScore.round()}%',
        'label': 'Avg Score'
      },
      {
        'icon': '🏅',
        'value': '${prog.earnedAchievements.length}',
        'label': 'Badges'
      },
      {'icon': '🔥', 'value': '${_getStreak()}', 'label': 'Streak'},
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 2.2,
      children: items
          .map(
            (item) => Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.07),
                    AppColors.primaryLight.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.12),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item['icon']!,
                    style: const TextStyle(fontSize: 22),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['value']!,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        item['label']!,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Data Management
// ─────────────────────────────────────────────────────────────────────────────
class _DataManagement extends StatelessWidget {
  final dynamic prog;
  final BuildContext context;

  const _DataManagement({required this.prog, required this.context});

  @override
  Widget build(BuildContext outerContext) {
    return GestureDetector(
      onTap: () => showDialog(
        context: outerContext,
        builder: (ctx) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text('🗑️', style: TextStyle(fontSize: 32)),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Clear All Progress?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textDark,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'This will permanently delete all game history and achievements. This cannot be undone.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textLight,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.of(ctx).pop(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Center(
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMid,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          prog.clearHistory();
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(outerContext).showSnackBar(
                            SnackBar(
                              content: const Text('Progress cleared'),
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: AppColors.error,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              margin: const EdgeInsets.all(16),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.error.withOpacity(0.35),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Center(
                            child: Text(
                              'Clear All',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.error.withOpacity(0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Icon(Icons.delete_outline_rounded,
                    color: AppColors.error, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Clear All Progress',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.error,
                    ),
                  ),
                  Text(
                    'Removes all game history & achievements',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.error.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.error.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// About Card
// ─────────────────────────────────────────────────────────────────────────────
class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kids Learning Game Builder helps parents and teachers create unlimited educational games and printable worksheets for children aged 4–9. Learning made fun, customizable, and accessible — on screen or offline!',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textLight,
            height: 1.65,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withOpacity(0.1),
                AppColors.primaryLight.withOpacity(0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.15),
            ),
          ),
          child: Column(
            children: [
              const Text(
                '💜',
                style: TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 4),
              const Text(
                'Made with love for little learners',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Version 1.0.0',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.primary.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Animated Section Wrapper
// ─────────────────────────────────────────────────────────────────────────────
class _AnimatedSection extends StatefulWidget {
  final String title;
  final Widget child;
  final int delay;

  const _AnimatedSection({
    required this.title,
    required this.child,
    this.delay = 0,
  });

  @override
  State<_AnimatedSection> createState() => _AnimatedSectionState();
}

class _AnimatedSectionState extends State<_AnimatedSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textMid,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 14),
              widget.child,
            ],
          ),
        ),
      ),
    );
  }
}
