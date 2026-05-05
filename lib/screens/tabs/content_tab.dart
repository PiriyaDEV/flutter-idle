// lib/screens/tabs/content_tab.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:provider/provider.dart';
import '../../models/idol.dart';
import '../../services/game_state.dart';
import '../../utils/theme.dart';

class ContentTab extends StatefulWidget {
  const ContentTab({super.key});

  @override
  State<ContentTab> createState() => _ContentTabState();
}

class _ContentTabState extends State<ContentTab> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    // Refresh every second to update cooldown timers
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
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTrendBanner(game),
              const SizedBox(height: 16),
              Text('CONTENT STUDIO', style: AppTheme.labelStyle),
              const SizedBox(height: 8),
              Text(
                'Create content to earn fans & money',
                style: AppTheme.bodyStyle,
              ),
              const SizedBox(height: 16),
              ...game.contentActivities.asMap().entries.map((entry) =>
                  _buildActivityCard(context, game, entry.value, entry.key)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrendBanner(GameState game) {
    if (game.currentTrend == null || !game.currentTrend!.isActive) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Text('📊', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 12),
            Text('No active trends. Check back soon!',
                style: AppTheme.bodyStyle),
          ],
        ),
      );
    }

    final trend = game.currentTrend!;
    final remaining = trend.expiresAt.difference(DateTime.now());
    final mins = remaining.inMinutes;
    final secs = remaining.inSeconds % 60;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.accentOrange.withOpacity(0.2),
            AppTheme.accent.withOpacity(0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.accent.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Text(trend.emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'TRENDING NOW',
                      style: AppTheme.labelStyle.copyWith(color: AppTheme.accent),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.accentOrange,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '${trend.multiplier.toStringAsFixed(1)}x',
                        style: GoogleFonts.poppins(
                          fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                Text(
                  trend.style,
                  style: GoogleFonts.poppins(
                    fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                Text(trend.description,
                    style: AppTheme.bodyStyle.copyWith(fontSize: 12)),
              ],
            ),
          ),
          Column(
            children: [
              Text(
                '${mins}m ${secs}s',
                style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.accent),
              ),
              Text('remaining', style: AppTheme.labelStyle.copyWith(fontSize: 9)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.05);
  }

  Widget _buildActivityCard(BuildContext context, GameState game,
      ContentActivity activity, int index) {
    final isAvailable = activity.isAvailable;
    final hasMembers = game.hiredIdols.length >= activity.minMembers;
    final canUse = isAvailable && hasMembers;

    final remaining = activity.remainingCooldown;
    final mins = remaining.inMinutes;
    final secs = remaining.inSeconds % 60;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: canUse
              ? AppTheme.primary.withOpacity(0.4)
              : AppTheme.bgCardLight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                // Emoji + cooldown ring
                SizedBox(
                  width: 60,
                  height: 60,
                  child: CircularPercentIndicator(
                    radius: 30,
                    lineWidth: 3,
                    percent: activity.cooldownProgress.clamp(0.0, 1.0),
                    backgroundColor: AppTheme.bgCardLight,
                    progressColor: isAvailable ? AppTheme.primary : AppTheme.secondary,
                    center: Text(activity.emoji,
                        style: const TextStyle(fontSize: 26)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.name,
                        style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w700,
                          color: Colors.white),
                      ),
                      Text(activity.description,
                          style: AppTheme.bodyStyle.copyWith(fontSize: 12)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _buildRewardChip(
                              '⭐ +${_formatReward(activity.fanReward, game)}',
                              AppTheme.primary),
                          const SizedBox(width: 6),
                          _buildRewardChip(
                              '💰 +${_formatReward(activity.moneyReward, game)}',
                              AppTheme.accent),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Requirements row
            if (!hasMembers)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Text('⚠️', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 8),
                    Text(
                      'Need ${activity.minMembers} members (have ${game.hiredIdols.length})',
                      style: AppTheme.labelStyle.copyWith(color: Colors.redAccent),
                    ),
                  ],
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  gradient: canUse ? AppTheme.mainGradient : null,
                  color: canUse ? null : AppTheme.bgCardLight,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: canUse
                      ? [BoxShadow(
                          color: AppTheme.primary.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        )]
                      : null,
                ),
                child: ElevatedButton(
                  onPressed: canUse
                      ? () {
                          final success = game.doContent(activity);
                          if (success) {
                            _showSuccessSnack(context, activity, game);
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
                  child: Text(
                    isAvailable
                        ? '${activity.emoji} ${activity.name}'
                        : '⏳ ${mins}m ${secs}s',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ).animate(delay: (index * 80).ms).fadeIn().slideX(begin: 0.05);
  }

  String _formatReward(int base, GameState game) {
    double multiplier = game.fanGrowthMultiplier;
    if (game.currentTrend != null && game.currentTrend!.isActive) {
      multiplier *= game.currentTrend!.multiplier;
    }
    final val = (base * multiplier).round();
    if (val >= 1000) return '${(val / 1000).toStringAsFixed(1)}K';
    return '$val';
  }

  Widget _buildRewardChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(
            fontSize: 10, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }

  void _showSuccessSnack(BuildContext context, ContentActivity activity,
      GameState game) {
    final trendActive = game.currentTrend?.isActive ?? false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Text(activity.emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                trendActive
                    ? '${activity.name} — TREND BOOST! 🔥'
                    : '${activity.name} complete!',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: trendActive ? AppTheme.accentOrange : AppTheme.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
