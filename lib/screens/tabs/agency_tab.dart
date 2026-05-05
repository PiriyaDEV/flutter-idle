// lib/screens/tabs/agency_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/idol.dart';
import '../../services/game_state.dart';
import '../../utils/theme.dart';

class AgencyTab extends StatelessWidget {
  const AgencyTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, game, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGroupCard(game),
              const SizedBox(height: 16),
              _buildFanStats(game),
              const SizedBox(height: 16),
              _buildMilestones(game),
              const SizedBox(height: 16),
              _buildMemberGrid(game),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGroupCard(GameState game) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.mainGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.groupName.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 3,
                    ),
                  ),
                  Text(
                    game.agencyName,
                    style: GoogleFonts.poppins(
                        fontSize: 13, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  _buildStyleBadge(game.groupStyle),
                ],
              ),
              const Spacer(),
              Column(
                children: game.hiredIdols.take(4).map((idol) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(idol.emoji, style: const TextStyle(fontSize: 24)),
                )).toList(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatPill('⭐', '${game.formatNumber(game.fans)} fans', Colors.white),
              const SizedBox(width: 10),
              _buildStatPill('💰', '฿${game.formatNumber(game.money)}', AppTheme.accent),
              const SizedBox(width: 10),
              _buildStatPill('🎵', '${game.songsReleased} songs', Colors.white70),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1);
  }

  Widget _buildStyleBadge(GroupStyle style) {
    final map = {
      GroupStyle.cute: ('🌸', 'CUTE CONCEPT'),
      GroupStyle.hiphop: ('🔥', 'HIP-HOP'),
      GroupStyle.traditional: ('🌺', 'TRADITIONAL FUSION'),
      GroupStyle.street: ('⚡', 'STREET FASHION'),
      GroupStyle.ballad: ('🎶', 'BALLAD'),
    };
    final (emoji, label) = map[style]!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$emoji $label',
        style: GoogleFonts.poppins(
          fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
      ),
    );
  }

  Widget _buildStatPill(String emoji, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _buildFanStats(GameState game) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('FAN BREAKDOWN', style: AppTheme.labelStyle),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildFanGroupCard('💙', 'Casual', game.fanGroups[0].count, AppTheme.fanCasual, game),
              const SizedBox(width: 10),
              _buildFanGroupCard('💗', 'Hardcore', game.fanGroups[1].count, AppTheme.fanHardcore, game),
              const SizedBox(width: 10),
              _buildFanGroupCard('💛', 'Fan Club', game.fanGroups[2].count, AppTheme.fanFC, game),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.bgCardLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Text('💎', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Passive Income', style: AppTheme.labelStyle),
                    Text(
                      '฿${_calcPassiveIncome(game)}/sec',
                      style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.accent),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate(delay: 100.ms).fadeIn();
  }

  String _calcPassiveIncome(GameState game) {
    double income = 0;
    for (final group in game.fanGroups) {
      income += group.count * group.incomePerFan * game.fanIncomeMultiplier;
    }
    return income < 1 ? income.toStringAsFixed(3) : game.formatNumber(income);
  }

  Widget _buildFanGroupCard(String emoji, String label, double count, Color color, GameState game) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(
              game.formatNumber(count),
              style: GoogleFonts.poppins(
                fontSize: 16, fontWeight: FontWeight.w800, color: color),
            ),
            Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildMilestones(GameState game) {
    final milestones = [
      {'fans': 100, 'label': '100 Fans', 'reward': 'Unlock Mini Concert'},
      {'fans': 1000, 'label': '1K Fans', 'reward': 'Trend Bonus +10%'},
      {'fans': 10000, 'label': '10K Fans', 'reward': 'Unlock University Festival'},
      {'fans': 100000, 'label': '100K Fans', 'reward': 'National Stars!'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('MILESTONES', style: AppTheme.labelStyle),
        const SizedBox(height: 12),
        ...milestones.map((m) {
          final target = (m['fans'] as int).toDouble();
          final progress = (game.fans / target).clamp(0.0, 1.0);
          final done = game.fans >= target;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: done ? AppTheme.primary.withOpacity(0.1) : AppTheme.bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: done ? AppTheme.primary.withOpacity(0.4) : AppTheme.bgCardLight,
              ),
            ),
            child: Row(
              children: [
                Text(done ? '✅' : '🎯', style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(m['label'] as String,
                              style: AppTheme.bodyStyle.copyWith(
                                  color: done ? AppTheme.primary : AppTheme.textPrimary,
                                  fontWeight: FontWeight.w600)),
                          Text(
                            done ? 'DONE!' : '${game.formatNumber(game.fans)}/${game.formatNumber(target)}',
                            style: AppTheme.labelStyle.copyWith(
                                color: done ? AppTheme.primary : AppTheme.textSecondary),
                          ),
                        ],
                      ),
                      if (!done) ...[
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: AppTheme.bgCardLight,
                            valueColor: const AlwaysStoppedAnimation(AppTheme.primary),
                            minHeight: 4,
                          ),
                        ),
                      ],
                      Text(
                        m['reward'] as String,
                        style: AppTheme.labelStyle.copyWith(
                            color: AppTheme.accent, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    ).animate(delay: 200.ms).fadeIn();
  }

  Widget _buildMemberGrid(GameState game) {
    if (game.hiredIdols.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('YOUR MEMBERS', style: AppTheme.labelStyle),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 1.6,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: game.hiredIdols.length,
          itemBuilder: (ctx, i) {
            final idol = game.hiredIdols[i];
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: AppTheme.cardGradient,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  Text(idol.emoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(idol.name,
                            style: GoogleFonts.poppins(
                                fontSize: 13, fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        Text(
                          'Avg: ${idol.stats.average.toStringAsFixed(0)}',
                          style: AppTheme.labelStyle.copyWith(color: AppTheme.primary, fontSize: 10),
                        ),
                        if (idol.isTraining)
                          Text('Training ${idol.currentTraining?.name ?? ''}...',
                              style: AppTheme.labelStyle.copyWith(
                                  color: AppTheme.accent, fontSize: 9)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    ).animate(delay: 300.ms).fadeIn();
  }
}
