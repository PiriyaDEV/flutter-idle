// lib/screens/tabs/upgrade_tab.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../models/idol.dart';
import '../../services/game_state.dart';
import '../../utils/theme.dart';

class UpgradeTab extends StatelessWidget {
  const UpgradeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, game, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBonusOverview(game),
              const SizedBox(height: 20),
              Text('AGENCY UPGRADES', style: AppTheme.labelStyle),
              const SizedBox(height: 12),
              ...game.upgrades.asMap().entries.map((e) =>
                  _buildUpgradeCard(context, game, e.value, e.key)),
              const SizedBox(height: 20),
              _buildStageInfo(game),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBonusOverview(GameState game) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CURRENT BONUSES', style: AppTheme.labelStyle),
          const SizedBox(height: 14),
          Row(
            children: [
              _buildBonusItem('🏋️', 'Training Speed',
                  '${game.trainingSpeedMultiplier.toStringAsFixed(1)}x', AppTheme.secondary),
              _buildBonusItem('📈', 'Fan Growth',
                  '${game.fanGrowthMultiplier.toStringAsFixed(1)}x', AppTheme.primary),
              _buildBonusItem('💰', 'Fan Income',
                  '${game.fanIncomeMultiplier.toStringAsFixed(1)}x', AppTheme.accent),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildBonusItem(String emoji, String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 18, fontWeight: FontWeight.w800, color: color),
          ),
          Text(label,
              style: AppTheme.labelStyle.copyWith(fontSize: 9),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildUpgradeCard(BuildContext context, GameState game,
      UpgradeItem upgrade, int index) {
    final canAfford = game.money >= upgrade.nextCost;
    final isMaxed = upgrade.isMaxed;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMaxed
              ? AppTheme.accent.withOpacity(0.4)
              : canAfford
                  ? AppTheme.primary.withOpacity(0.3)
                  : AppTheme.bgCardLight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: isMaxed
                        ? const LinearGradient(
                            colors: [AppTheme.accent, Color(0xFFFF8F00)])
                        : AppTheme.mainGradient,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Center(
                    child: Text(upgrade.emoji,
                        style: const TextStyle(fontSize: 26)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              upgrade.name,
                              style: GoogleFonts.poppins(
                                fontSize: 15, fontWeight: FontWeight.w700,
                                color: Colors.white),
                            ),
                          ),
                          if (isMaxed)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.accent.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text('MAX ⭐',
                                  style: AppTheme.labelStyle.copyWith(
                                      color: AppTheme.accent, fontSize: 10)),
                            ),
                        ],
                      ),
                      Text(upgrade.description,
                          style: AppTheme.bodyStyle.copyWith(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Level indicator
            Row(
              children: [
                Text('Level: ', style: AppTheme.labelStyle),
                ...List.generate(upgrade.maxLevel, (i) => Container(
                  margin: const EdgeInsets.only(right: 4),
                  width: 20,
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: i < upgrade.level ? AppTheme.mainGradient : null,
                    color: i >= upgrade.level ? AppTheme.bgCardLight : null,
                    borderRadius: BorderRadius.circular(4),
                  ),
                )),
                const Spacer(),
                Text('${upgrade.level}/${upgrade.maxLevel}',
                    style: AppTheme.labelStyle.copyWith(color: AppTheme.textPrimary)),
              ],
            ),
            const SizedBox(height: 12),

            // Upgrade button
            if (!isMaxed)
              Container(
                decoration: BoxDecoration(
                  gradient: canAfford ? AppTheme.mainGradient : null,
                  color: canAfford ? null : AppTheme.bgCardLight,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: canAfford
                      ? [BoxShadow(
                          color: AppTheme.primary.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        )]
                      : null,
                ),
                child: ElevatedButton(
                  onPressed: canAfford
                      ? () {
                          final success = game.buyUpgrade(upgrade);
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    '${upgrade.emoji} ${upgrade.name} upgraded to Level ${upgrade.level}!'),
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
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    minimumSize: const Size(double.infinity, 44),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        canAfford ? 'Upgrade — ' : 'Need — ',
                        style: GoogleFonts.poppins(
                          fontSize: 14, fontWeight: FontWeight.w600,
                          color: Colors.white),
                      ),
                      Text(
                        '฿${upgrade.nextCost.toStringAsFixed(0)}',
                        style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w800,
                          color: canAfford ? AppTheme.accent : AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('🌟', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text('Fully Upgraded!',
                        style: GoogleFonts.poppins(
                          fontSize: 14, fontWeight: FontWeight.w700,
                          color: AppTheme.accent)),
                  ],
                ),
              ),
          ],
        ),
      ),
    ).animate(delay: (index * 80).ms).fadeIn().slideY(begin: 0.1);
  }

  Widget _buildStageInfo(GameState game) {
    final stages = [
      {'name': 'Small Studio', 'emoji': '🏠', 'req': '0 songs', 'done': true},
      {'name': 'RCA Studio', 'emoji': '🎭', 'req': '10 songs',
          'done': game.songsReleased >= 10},
      {'name': 'Bangkok Arena', 'emoji': '🏟️', 'req': '30 songs',
          'done': game.songsReleased >= 30},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('VENUE PROGRESSION', style: AppTheme.labelStyle),
        const SizedBox(height: 12),
        ...stages.map((s) {
          final isCurrent = s['name'] == game.currentStage;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: isCurrent ? AppTheme.mainGradient : null,
              color: isCurrent ? null : AppTheme.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCurrent
                    ? Colors.transparent
                    : (s['done'] as bool)
                        ? AppTheme.primary.withOpacity(0.2)
                        : AppTheme.bgCardLight,
              ),
            ),
            child: Row(
              children: [
                Text(s['emoji'] as String, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s['name'] as String,
                          style: GoogleFonts.poppins(
                            fontSize: 15, fontWeight: FontWeight.w700,
                            color: Colors.white)),
                      Text('Unlock: ${s['req']}',
                          style: AppTheme.labelStyle.copyWith(
                              color: isCurrent
                                  ? Colors.white70
                                  : AppTheme.textSecondary,
                              fontSize: 11)),
                    ],
                  ),
                ),
                if (isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('CURRENT',
                        style: AppTheme.labelStyle.copyWith(
                            color: Colors.white, fontSize: 9)),
                  )
                else if (s['done'] as bool)
                  const Icon(Icons.check_circle, color: AppTheme.accent, size: 22)
                else
                  Text(
                    '${game.songsReleased} songs',
                    style: AppTheme.labelStyle.copyWith(color: AppTheme.textSecondary),
                  ),
              ],
            ),
          );
        }),
      ],
    ).animate(delay: 200.ms).fadeIn();
  }
}
