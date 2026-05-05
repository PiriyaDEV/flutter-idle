// lib/screens/main_game_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/game_state.dart';
import '../utils/theme.dart';
import 'tabs/agency_tab.dart';
import 'tabs/content_tab.dart';
import 'tabs/idol_tab.dart';
import 'tabs/upgrade_tab.dart';

class MainGameScreen extends StatefulWidget {
  const MainGameScreen({super.key});

  @override
  State<MainGameScreen> createState() => _MainGameScreenState();
}

class _MainGameScreenState extends State<MainGameScreen> {
  int _currentTab = 0;

  final List<Map<String, dynamic>> _tabs = [
    {'icon': '🏠', 'label': 'Agency'},
    {'icon': '🎵', 'label': 'Content'},
    {'icon': '👥', 'label': 'Idols'},
    {'icon': '⬆️', 'label': 'Upgrades'},
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<GameState>(
      builder: (context, game, _) {
        return Scaffold(
          backgroundColor: AppTheme.bgDark,
          body: Stack(
            children: [
              Column(
                children: [
                  _buildTopBar(game),
                  Expanded(child: _buildCurrentTab()),
                  _buildBottomNav(),
                ],
              ),
              // Viral event overlay
              if (game.showingViralEvent) _buildViralOverlay(game),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTopBar(GameState game) {
    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        decoration: const BoxDecoration(
          color: AppTheme.bgCard,
          border: Border(bottom: BorderSide(color: Color(0xFF2A2A3E))),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Agency name & stage
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.agencyName,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              game.currentStage,
                              style: AppTheme.labelStyle.copyWith(
                                color: AppTheme.primary, fontSize: 10),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Resources
                _buildResourceChip('💰', '฿${game.formatNumber(game.money)}', AppTheme.accent),
                const SizedBox(width: 8),
                _buildResourceChip('⭐', game.formatNumber(game.fans), AppTheme.primary),
              ],
            ),
            // Trend banner
            if (game.currentTrend != null && game.currentTrend!.isActive)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.accentOrange.withOpacity(0.2),
                      AppTheme.accent.withOpacity(0.2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.accent.withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 6),
                    Text(
                      'TRENDING: ${game.currentTrend!.emoji} ${game.currentTrend!.style} — ${game.currentTrend!.multiplier.toStringAsFixed(1)}x boost!',
                      style: AppTheme.labelStyle.copyWith(
                        color: AppTheme.accent, fontSize: 11),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceChip(String emoji, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 13, fontWeight: FontWeight.w700, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTab() {
    switch (_currentTab) {
      case 0:
        return const AgencyTab();
      case 1:
        return const ContentTab();
      case 2:
        return const IdolTab();
      case 3:
        return const UpgradeTab();
      default:
        return const AgencyTab();
    }
  }

  Widget _buildBottomNav() {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          color: AppTheme.bgCard,
          border: Border(top: BorderSide(color: Color(0xFF2A2A3E))),
        ),
        child: Row(
          children: List.generate(_tabs.length, (i) {
            final isActive = i == _currentTab;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _currentTab = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: isActive ? AppTheme.primary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _tabs[i]['icon'],
                        style: TextStyle(
                          fontSize: 22,
                          color: isActive ? null : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _tabs[i]['label'],
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                          color: isActive ? AppTheme.primary : AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildViralOverlay(GameState game) {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 40),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: AppTheme.mainGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.6),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🚀', style: TextStyle(fontSize: 60)),
                const SizedBox(height: 16),
                Text(
                  'VIRAL MOMENT!',
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  game.viralMessage,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  '+HUGE FAN SPIKE! 📈',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
