// lib/screens/audition_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:provider/provider.dart';
import '../models/idol.dart';
import '../services/game_state.dart';
import '../utils/theme.dart';
import 'main_game_screen.dart';

class AuditionScreen extends StatefulWidget {
  const AuditionScreen({super.key});

  @override
  State<AuditionScreen> createState() => _AuditionScreenState();
}

class _AuditionScreenState extends State<AuditionScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, game, _) {
        return Scaffold(
          backgroundColor: AppTheme.bgDark,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(game),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: game.availableTrainees.length,
                    itemBuilder: (ctx, i) => _buildTraineeCard(
                      context, game, game.availableTrainees[i], i),
                  ),
                ),
                _buildBottomBar(context, game),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(GameState game) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AUDITIONS', style: AppTheme.labelStyle.copyWith(color: AppTheme.primary)),
                  Text('Choose your members', style: AppTheme.headingStyle),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: AppTheme.mainGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Text('💰', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 6),
                    Text(
                      '฿${game.money.toStringAsFixed(0)}',
                      style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Slots
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${game.hiredIdols.length} / ${game.targetSize} members hired',
                  style: AppTheme.bodyStyle.copyWith(color: AppTheme.textPrimary),
                ),
                Row(
                  children: List.generate(game.targetSize, (i) => Container(
                    margin: const EdgeInsets.only(left: 4),
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: i < game.hiredIdols.length ? AppTheme.mainGradient : null,
                      color: i >= game.hiredIdols.length ? AppTheme.bgCardLight : null,
                    ),
                    child: Center(
                      child: i < game.hiredIdols.length
                          ? Text(game.hiredIdols[i].emoji, style: const TextStyle(fontSize: 14))
                          : const Icon(Icons.add, color: AppTheme.textSecondary, size: 14),
                    ),
                  )),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms);
  }

  Widget _buildTraineeCard(BuildContext context, GameState game, Idol idol, int index) {
    final canAfford = game.money >= idol.contractCost;
    final slotsAvailable = game.hiredIdols.length < game.targetSize;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primary.withOpacity(0.15),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                // Avatar
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: idol.gender == Gender.female
                        ? AppTheme.mainGradient
                        : const LinearGradient(
                            colors: [Color(0xFF7C4DFF), Color(0xFF448AFF)]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(idol.emoji, style: const TextStyle(fontSize: 32)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(idol.name,
                              style: GoogleFonts.poppins(
                                  fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                          const SizedBox(width: 8),
                          Text(idol.thaiName,
                              style: AppTheme.bodyStyle.copyWith(color: AppTheme.primary)),
                        ],
                      ),
                      Row(
                        children: [
                          _buildTag(idol.personality, AppTheme.secondary),
                          const SizedBox(width: 6),
                          _buildTag(
                            idol.gender == Gender.female ? '👧 Girl' : '👦 Boy',
                            idol.gender == Gender.female
                                ? AppTheme.primary
                                : const Color(0xFF448AFF),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Cost badge
                Column(
                  children: [
                    Text('CONTRACT', style: AppTheme.labelStyle.copyWith(fontSize: 9)),
                    Text(
                      '฿${idol.contractCost.toStringAsFixed(0)}',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: canAfford ? AppTheme.accent : AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Stats
            _buildStatRow('🎤 Vocal', idol.stats.vocal / 100),
            const SizedBox(height: 6),
            _buildStatRow('💃 Dance', idol.stats.dance / 100),
            const SizedBox(height: 6),
            _buildStatRow('✨ Charm', idol.stats.charm / 100),
            const SizedBox(height: 16),
            // Hire button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: canAfford && slotsAvailable
                    ? () {
                        final success = game.hireIdol(idol);
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('🎉 ${idol.name} joined your group!'),
                              backgroundColor: AppTheme.primary,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        }
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: canAfford && slotsAvailable
                      ? AppTheme.primary
                      : AppTheme.bgCardLight,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: Text(
                  !slotsAvailable
                      ? 'Group Full'
                      : !canAfford
                          ? 'Need ฿${idol.contractCost.toStringAsFixed(0)}'
                          : 'Sign Contract 🤝',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: (index * 100).ms).fadeIn().slideY(begin: 0.2);
  }

  Widget _buildStatRow(String label, double value) {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 11)),
        ),
        Expanded(
          child: LinearPercentIndicator(
            percent: value.clamp(0.0, 1.0),
            lineHeight: 8,
            backgroundColor: AppTheme.bgCardLight,
            linearGradient: AppTheme.mainGradient,
            barRadius: const Radius.circular(4),
            padding: EdgeInsets.zero,
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 30,
          child: Text(
            '${(value * 100).toInt()}',
            style: AppTheme.labelStyle.copyWith(color: AppTheme.textPrimary),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, GameState game) {
    final canStart = game.hiredIdols.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        border: Border(top: BorderSide(color: AppTheme.primary.withOpacity(0.2))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (game.hiredIdols.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Hire at least 1 member to start',
                style: AppTheme.bodyStyle.copyWith(color: AppTheme.textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
          Container(
            decoration: BoxDecoration(
              gradient: canStart ? AppTheme.mainGradient : null,
              color: canStart ? null : AppTheme.bgCardLight,
              borderRadius: BorderRadius.circular(12),
              boxShadow: canStart
                  ? [BoxShadow(
                      color: AppTheme.primary.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    )]
                  : null,
            ),
            child: ElevatedButton(
              onPressed: canStart
                  ? () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const MainGameScreen()))
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                canStart
                    ? 'Launch ${game.groupName}! 🚀'
                    : 'Need at least 1 member',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
