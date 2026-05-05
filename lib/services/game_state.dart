// lib/services/game_state.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/idol.dart';

class GameState extends ChangeNotifier {
  // Agency info
  String agencyName = 'Star Rising Agency';
  GroupStyle groupStyle = GroupStyle.cute;
  String groupName = 'BLOSSOM';
  int targetSize = 4;
  bool setupComplete = false;

  // Resources
  double money = 5000;
  double fans = 0;
  double totalFansEarned = 0;

  // Idols
  List<Idol> availableTrainees = [];
  List<Idol> hiredIdols = [];

  // Content
  late List<ContentActivity> contentActivities;

  // Fan groups
  List<FanGroup> fanGroups = [
    FanGroup(type: 'casual', count: 0, incomePerFan: 0.001),
    FanGroup(type: 'hardcore', count: 0, incomePerFan: 0.005),
    FanGroup(type: 'fc', count: 0, incomePerFan: 0.02),
  ];

  // Trends
  TrendEvent? currentTrend;

  // Upgrades
  late List<UpgradeItem> upgrades;

  // Stats
  double fanIncomeMultiplier = 1.0;
  double fanGrowthMultiplier = 1.0;
  double trainingSpeedMultiplier = 1.0;

  // Viral event
  bool showingViralEvent = false;
  String viralMessage = '';

  // Stage
  String currentStage = 'Small Studio';
  int songsReleased = 0;

  Timer? _idleTimer;
  Timer? _trendTimer;
  Timer? _trainingCheckTimer;
  final Random _rng = Random();

  GameState() {
    _initContent();
    _initUpgrades();
    _generateTrainees();
    _startIdleLoop();
    _startTrendCycle();
    _startTrainingCheck();
  }

  void _initContent() {
    contentActivities = [
      ContentActivity(
        id: 'post_social',
        name: 'Post Social Media',
        emoji: '📱',
        description: 'Share a cute selfie or BTS moment',
        fanReward: 50,
        moneyReward: 100,
        cooldownMinutes: 1,
        minMembers: 1,
      ),
      ContentActivity(
        id: 'release_song',
        name: 'Release Song',
        emoji: '🎵',
        description: 'Drop a new single and watch fans flood in',
        fanReward: 500,
        moneyReward: 1000,
        cooldownMinutes: 10,
        minMembers: 2,
      ),
      ContentActivity(
        id: 'shoot_mv',
        name: 'Shoot MV',
        emoji: '🎬',
        description: 'Film a music video for maximum exposure',
        fanReward: 1200,
        moneyReward: 800,
        cooldownMinutes: 20,
        minMembers: 2,
      ),
      ContentActivity(
        id: 'mini_concert',
        name: 'Mall Showcase',
        emoji: '🎤',
        description: 'Perform at a Bangkok shopping center',
        fanReward: 800,
        moneyReward: 2000,
        cooldownMinutes: 30,
        minMembers: 3,
      ),
      ContentActivity(
        id: 'university_fest',
        name: 'University Festival',
        emoji: '🏫',
        description: 'Perform at a uni campus event',
        fanReward: 2000,
        moneyReward: 3000,
        cooldownMinutes: 60,
        minMembers: 3,
      ),
    ];
  }

  void _initUpgrades() {
    upgrades = [
      UpgradeItem(
        id: 'better_studio',
        name: 'Upgrade Studio',
        description: 'Better practice room = faster training',
        emoji: '🏠',
        cost: 500,
        maxLevel: 5,
        effect: 0.2,
        effectType: 'trainingSpeed',
      ),
      UpgradeItem(
        id: 'social_manager',
        name: 'Social Media Manager',
        description: 'Boost fan growth rate passively',
        emoji: '💻',
        cost: 1000,
        maxLevel: 5,
        effect: 0.25,
        effectType: 'fanGrowth',
      ),
      UpgradeItem(
        id: 'merch_store',
        name: 'Open Merch Store',
        description: 'Fans spend money on lightsticks & albums',
        emoji: '🛍️',
        cost: 2000,
        maxLevel: 5,
        effect: 0.3,
        effectType: 'fanIncome',
      ),
      UpgradeItem(
        id: 'fanclub',
        name: 'Official Fan Club',
        description: 'Convert hardcore fans to FC members',
        emoji: '💎',
        cost: 5000,
        maxLevel: 3,
        effect: 0.15,
        effectType: 'fanConversion',
      ),
    ];
  }

  void _generateTrainees() {
    final femaleNames = [
      {'en': 'Fern', 'th': 'เฟิน'},
      {'en': 'Mint', 'th': 'มิ้นท์'},
      {'en': 'Ploy', 'th': 'พลอย'},
      {'en': 'Pim', 'th': 'พิม'},
      {'en': 'Nam', 'th': 'น้ำ'},
      {'en': 'Aom', 'th': 'อ้อม'},
      {'en': 'Dao', 'th': 'ดาว'},
      {'en': 'Nong', 'th': 'น้อง'},
    ];
    final maleNames = [
      {'en': 'Bright', 'th': 'ไบร์ท'},
      {'en': 'Win', 'th': 'วิน'},
      {'en': 'Gulf', 'th': 'กัลฟ์'},
      {'en': 'Mew', 'th': 'มิว'},
      {'en': 'Off', 'th': 'ออฟ'},
      {'en': 'Gun', 'th': 'กัน'},
      {'en': 'Krist', 'th': 'คริสต์'},
      {'en': 'New', 'th': 'นิว'},
    ];
    final personalities = [
      'Cheerful', 'Mysterious', 'Charismatic', 'Shy', 'Energetic', 'Cool',
    ];
    final femaleEmojis = ['👧', '🌸', '💫', '🌺', '✨', '🌼'];
    final maleEmojis = ['👦', '⚡', '🔥', '💎', '🌟', '🎯'];

    availableTrainees = [];

    for (int i = 0; i < 6; i++) {
      final isFemale = i < 4;
      final names = isFemale ? femaleNames : maleNames;
      final emojis = isFemale ? femaleEmojis : maleEmojis;
      final nameIdx = _rng.nextInt(names.length);
      final stats = IdolStats.random();
      final baseCost = 300 + _rng.nextInt(700).toDouble();
      // Higher stats = higher cost
      final statBonus = stats.average * 5;

      availableTrainees.add(Idol(
        id: 'trainee_$i',
        name: names[nameIdx]['en']!,
        thaiName: names[nameIdx]['th']!,
        gender: isFemale ? Gender.female : Gender.male,
        stats: stats,
        contractCost: baseCost + statBonus,
        emoji: emojis[_rng.nextInt(emojis.length)],
        personality: personalities[_rng.nextInt(personalities.length)],
      ));
    }
  }

  void completeSetup({
    required String agency,
    required String group,
    required GroupStyle style,
    required int size,
  }) {
    agencyName = agency;
    groupName = group;
    groupStyle = style;
    targetSize = size;
    setupComplete = true;
    notifyListeners();
  }

  bool hireIdol(Idol idol) {
    if (money < idol.contractCost) return false;
    if (hiredIdols.length >= targetSize) return false;
    money -= idol.contractCost;
    idol.isHired = true;
    hiredIdols.add(idol);
    availableTrainees.remove(idol);
    notifyListeners();
    return true;
  }

  void startTraining(Idol idol, TrainingType type, int minutes) {
    idol.isTraining = true;
    idol.currentTraining = type;
    idol.trainingMinutes = minutes;
    idol.trainingEndTime = DateTime.now().add(Duration(
      milliseconds: (minutes * 60 * 1000 / trainingSpeedMultiplier).round(),
    ));
    notifyListeners();
  }

  void _completeTraining(Idol idol) {
    if (!idol.trainingComplete) return;
    final gain = 5.0 + _rng.nextDouble() * 5;
    switch (idol.currentTraining) {
      case TrainingType.vocal:
        idol.stats.vocal = min(100, idol.stats.vocal + gain);
        break;
      case TrainingType.dance:
        idol.stats.dance = min(100, idol.stats.dance + gain);
        break;
      case TrainingType.charm:
        idol.stats.charm = min(100, idol.stats.charm + gain);
        break;
      case null:
        break;
    }
    idol.isTraining = false;
    idol.currentTraining = null;
    idol.trainingEndTime = null;
    notifyListeners();
  }

  bool doContent(ContentActivity activity) {
    if (!activity.isAvailable) return false;
    if (hiredIdols.length < activity.minMembers) return false;

    activity.lastUsed = DateTime.now();

    // Calculate rewards based on idol stats and trends
    double statMultiplier = hiredIdols.isEmpty
        ? 1.0
        : hiredIdols.map((i) => i.stats.average).reduce((a, b) => a + b) /
            hiredIdols.length /
            50;
    statMultiplier = max(1.0, statMultiplier);

    double trendMultiplier = 1.0;
    if (currentTrend != null && currentTrend!.isActive) {
      trendMultiplier = currentTrend!.multiplier;
    }

    final earnedFans =
        (activity.fanReward * statMultiplier * trendMultiplier * fanGrowthMultiplier)
            .round()
            .toDouble();
    final earnedMoney = (activity.moneyReward * statMultiplier).round().toDouble();

    _addFans(earnedFans);
    money += earnedMoney;

    if (activity.id == 'release_song') {
      songsReleased++;
      _checkStageUnlock();
    }

    // Random viral event (5% chance)
    if (_rng.nextDouble() < 0.05) {
      _triggerViralEvent();
    }

    notifyListeners();
    return true;
  }

  void _addFans(double amount) {
    fans += amount;
    totalFansEarned += amount;

    // Distribute to fan groups
    fanGroups[0].count += amount * 0.7; // 70% casual
    fanGroups[1].count += amount * 0.25; // 25% hardcore
    fanGroups[2].count += amount * 0.05; // 5% FC
  }

  void _checkStageUnlock() {
    if (songsReleased >= 10 && currentStage == 'Small Studio') {
      currentStage = 'RCA Studio';
    } else if (songsReleased >= 30 && currentStage == 'RCA Studio') {
      currentStage = 'Bangkok Arena';
    }
  }

  bool buyUpgrade(UpgradeItem upgrade) {
    if (money < upgrade.nextCost) return false;
    if (upgrade.isMaxed) return false;

    money -= upgrade.nextCost;
    upgrade.level++;

    // Apply effect
    switch (upgrade.effectType) {
      case 'trainingSpeed':
        trainingSpeedMultiplier += upgrade.effect;
        break;
      case 'fanGrowth':
        fanGrowthMultiplier += upgrade.effect;
        break;
      case 'fanIncome':
        fanIncomeMultiplier += upgrade.effect;
        break;
      case 'fanConversion':
        // Convert some hardcore fans to FC
        final convert = fanGroups[1].count * 0.1;
        fanGroups[1].count -= convert;
        fanGroups[2].count += convert;
        break;
    }

    notifyListeners();
    return true;
  }

  void _startIdleLoop() {
    _idleTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      // Passive fan income
      double income = 0;
      for (final group in fanGroups) {
        income += group.count * group.incomePerFan * fanIncomeMultiplier;
      }
      money += income;

      // Slow passive fan growth
      final passiveGrowth = fans * 0.0001 * fanGrowthMultiplier;
      if (passiveGrowth > 0) {
        _addFans(passiveGrowth);
      }

      notifyListeners();
    });
  }

  void _startTrendCycle() {
    _trendTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _generateTrend();
    });
    _generateTrend(); // Generate first trend immediately
  }

  void _generateTrend() {
    final trends = [
      {'style': 'Cute Concept', 'emoji': '🌸', 'desc': 'Cute vibes trending on TikTok!'},
      {'style': 'Hip-Hop', 'emoji': '🔥', 'desc': 'Street style blowing up right now'},
      {'style': 'Traditional Fusion', 'emoji': '🌺', 'desc': 'Thai culture moment is HERE'},
      {'style': 'School Uniform', 'emoji': '📚', 'desc': 'School concept heating up'},
      {'style': 'Dark Concept', 'emoji': '🌙', 'desc': 'Dark mysterious concept trending'},
    ];

    final trend = trends[_rng.nextInt(trends.length)];
    currentTrend = TrendEvent(
      style: trend['style']!,
      emoji: trend['emoji']!,
      description: trend['desc']!,
      multiplier: 1.5 + _rng.nextDouble() * 0.5,
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
    );
    notifyListeners();
  }

  void _triggerViralEvent() {
    final messages = [
      '🔥 A clip went VIRAL on TikTok!',
      '📱 ${groupName} is trending #1!',
      '💫 International fans discovered ${groupName}!',
      '🎵 Your song went viral overseas!',
      '⭐ A celebrity shared your MV!',
    ];
    viralMessage = messages[_rng.nextInt(messages.length)];
    showingViralEvent = true;

    // Massive fan spike
    _addFans(fans * 0.3 + 500);
    money += 2000;

    // Auto-dismiss after 4 seconds
    Future.delayed(const Duration(seconds: 4), () {
      showingViralEvent = false;
      notifyListeners();
    });
  }

  void _startTrainingCheck() {
    _trainingCheckTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      bool changed = false;
      for (final idol in hiredIdols) {
        if (idol.isTraining && idol.trainingComplete) {
          _completeTraining(idol);
          changed = true;
        }
      }
      if (changed) notifyListeners();
    });
  }

  String formatNumber(double n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return n.toStringAsFixed(0);
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _trendTimer?.cancel();
    _trainingCheckTimer?.cancel();
    super.dispose();
  }
}
