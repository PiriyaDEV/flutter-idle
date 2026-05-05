// lib/screens/tabs/idol_tab.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:provider/provider.dart';
import '../../models/idol.dart';
import '../../services/game_state.dart';
import '../../utils/theme.dart';

class IdolTab extends StatefulWidget {
  const IdolTab({super.key});

  @override
  State<IdolTab> createState() => _IdolTabState();
}

class _IdolTabState extends State<IdolTab> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, game, _) {
        if (game.hiredIdols.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('😢', style: TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                Text('No members yet!', style: AppTheme.headingStyle),
                Text('Go to Auditions to hire idols',
                    style: AppTheme.bodyStyle),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTrainingInfo(game),
              const SizedBox(height: 16),
              Text('MEMBERS', style: AppTheme.labelStyle),
              const SizedBox(height: 12),
              ...game.hiredIdols.asMap().entries.map((e) =>
                  _buildIdolCard(context, game, e.value, e.key)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrainingInfo(GameState game) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.secondary.withOpacity(0.2),
            AppTheme.primary.withOpacity(0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.secondary.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Text('🏋️', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Training Speed: ${game.trainingSpeedMultiplier.toStringAsFixed(1)}x',
                    style: AppTheme.bodyStyle.copyWith(
                        color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                Text('Upgrade your studio to train faster!',
                    style: AppTheme.labelStyle.copyWith(fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIdolCard(BuildContext ctx, GameState game, Idol idol, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: idol.isTraining
              ? AppTheme.accent.withOpacity(0.5)
              : AppTheme.primary.withOpacity(0.15),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    gradient: idol.gender == Gender.female
                        ? AppTheme.mainGradient
                        : const LinearGradient(
                            colors: [Color(0xFF7C4DFF), Color(0xFF448AFF)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(idol.emoji, style: const TextStyle(fontSize: 28)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(idol.name,
                              style: GoogleFonts.poppins(
                                  fontSize: 18, fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                          const SizedBox(width: 8),
                          Text(idol.thaiName,
                              style: AppTheme.bodyStyle.copyWith(
                                  color: AppTheme.primary, fontSize: 12)),
                        ],
                      ),
                      Row(
                        children: [
                          _buildTag(idol.personality),
                          if (idol.isTraining) ...[
                            const SizedBox(width: 6),
                            _buildTag('Training ⚡', color: AppTheme.accent),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                // Overall score
                Column(
                  children: [
                    Text(
                      idol.stats.average.toStringAsFixed(0),
                      style: GoogleFonts.poppins(
                        fontSize: 28, fontWeight: FontWeight.w900,
                        color: AppTheme.primary),
                    ),
                    Text('AVG', style: AppTheme.labelStyle.copyWith(fontSize: 9)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Stats
            _buildStatBarRow('🎤', 'Vocal', idol.stats.vocal,
                AppTheme.primary, idol.isTraining && idol.currentTraining == TrainingType.vocal),
            const SizedBox(height: 8),
            _buildStatBarRow('💃', 'Dance', idol.stats.dance,
                AppTheme.secondary, idol.isTraining && idol.currentTraining == TrainingType.dance),
            const SizedBox(height: 8),
            _buildStatBarRow('✨', 'Charm', idol.stats.charm,
                AppTheme.accent, idol.isTraining && idol.currentTraining == TrainingType.charm),

            const SizedBox(height: 14),

            // Training section
            if (idol.isTraining) ...[
              _buildTrainingProgress(idol),
            ] else ...[
              _buildTrainingButtons(ctx, game, idol),
            ],
          ],
        ),
      ),
    ).animate(delay: (index * 100).ms).fadeIn().slideY(begin: 0.1);
  }

  Widget _buildStatBarRow(String emoji, String label, double value,
      Color color, bool isActive) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        SizedBox(
          width: 50,
          child: Text(
            label,
            style: AppTheme.labelStyle.copyWith(
              color: isActive ? color : AppTheme.textSecondary,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        Expanded(
          child: LinearPercentIndicator(
            percent: (value / 100).clamp(0.0, 1.0),
            lineHeight: 10,
            backgroundColor: AppTheme.bgCardLight,
            linearGradient: isActive
                ? LinearGradient(colors: [
                    color,
                    color.withOpacity(0.7),
                    color,
                  ])
                : LinearGradient(colors: [color, color.withOpacity(0.7)]),
            barRadius: const Radius.circular(5),
            padding: EdgeInsets.zero,
            animation: isActive,
            animationDuration: 1000,
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 32,
          child: Text(
            value.toStringAsFixed(0),
            style: GoogleFonts.poppins(
              fontSize: 12, fontWeight: FontWeight.w700,
              color: isActive ? color : AppTheme.textPrimary),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildTrainingProgress(Idol idol) {
    final progress = idol.trainingProgress;
    final remaining = idol.trainingEndTime != null
        ? idol.trainingEndTime!.difference(DateTime.now())
        : Duration.zero;
    final mins = remaining.inMinutes;
    final secs = remaining.inSeconds % 60;

    final trainingName = idol.currentTraining == TrainingType.vocal
        ? '🎤 Vocal Training'
        : idol.currentTraining == TrainingType.dance
            ? '💃 Dance Training'
            : '✨ Charm Training';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.accent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(trainingName,
                  style: AppTheme.bodyStyle.copyWith(
                      color: AppTheme.accent, fontWeight: FontWeight.w600)),
              Text(
                remaining.isNegative ? 'Done!' : '${mins}m ${secs}s',
                style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.accent),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: AppTheme.bgCardLight,
              valueColor: const AlwaysStoppedAnimation(AppTheme.accent),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${(progress * 100).toStringAsFixed(0)}% complete',
            style: AppTheme.labelStyle.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildTrainingButtons(BuildContext ctx, GameState game, Idol idol) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('TRAIN', style: AppTheme.labelStyle.copyWith(fontSize: 10)),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildTrainBtn(ctx, game, idol, TrainingType.vocal, '🎤', 'Vocal',
                AppTheme.primary, 30),
            const SizedBox(width: 8),
            _buildTrainBtn(ctx, game, idol, TrainingType.dance, '💃', 'Dance',
                AppTheme.secondary, 30),
            const SizedBox(width: 8),
            _buildTrainBtn(ctx, game, idol, TrainingType.charm, '✨', 'Charm',
                AppTheme.accent, 30),
          ],
        ),
      ],
    );
  }

  Widget _buildTrainBtn(BuildContext ctx, GameState game, Idol idol,
      TrainingType type, String emoji, String label, Color color, int minutes) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          game.startTraining(idol, type, minutes);
          ScaffoldMessenger.of(ctx).showSnackBar(
            SnackBar(
              content: Text('$emoji ${idol.name} started $label training!'),
              backgroundColor: color,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.4)),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 2),
              Text(label,
                  style: AppTheme.labelStyle.copyWith(
                      color: color, fontSize: 10, fontWeight: FontWeight.w700)),
              Text('${minutes}min',
                  style: AppTheme.labelStyle.copyWith(fontSize: 9)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(String text, {Color? color}) {
    final c = color ?? AppTheme.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: c.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: AppTheme.labelStyle.copyWith(color: c, fontSize: 10),
      ),
    );
  }
}
