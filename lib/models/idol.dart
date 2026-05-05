// lib/models/idol.dart
import 'dart:math';

enum Gender { female, male }

enum GroupStyle { cute, hiphop, traditional, street, ballad }

enum TrainingType { vocal, dance, charm }

class IdolStats {
  double vocal;
  double dance;
  double charm;

  IdolStats({
    required this.vocal,
    required this.dance,
    required this.charm,
  });

  double get total => vocal + dance + charm;
  double get average => total / 3;

  Map<String, dynamic> toJson() => {
        'vocal': vocal,
        'dance': dance,
        'charm': charm,
      };

  factory IdolStats.fromJson(Map<String, dynamic> json) => IdolStats(
        vocal: (json['vocal'] as num).toDouble(),
        dance: (json['dance'] as num).toDouble(),
        charm: (json['charm'] as num).toDouble(),
      );

  factory IdolStats.random() {
    final rng = Random();
    return IdolStats(
      vocal: 10 + rng.nextInt(40).toDouble(),
      dance: 10 + rng.nextInt(40).toDouble(),
      charm: 10 + rng.nextInt(40).toDouble(),
    );
  }
}

class Idol {
  final String id;
  final String name;
  final String thaiName;
  final Gender gender;
  IdolStats stats;
  double contractCost;
  bool isHired;
  bool isTraining;
  TrainingType? currentTraining;
  DateTime? trainingEndTime;
  int trainingMinutes;
  String emoji;
  String personality;

  Idol({
    required this.id,
    required this.name,
    required this.thaiName,
    required this.gender,
    required this.stats,
    required this.contractCost,
    this.isHired = false,
    this.isTraining = false,
    this.currentTraining,
    this.trainingEndTime,
    this.trainingMinutes = 0,
    required this.emoji,
    required this.personality,
  });

  double get trainingProgress {
    if (!isTraining || trainingEndTime == null || trainingMinutes == 0) return 0;
    final now = DateTime.now();
    final start = trainingEndTime!.subtract(Duration(minutes: trainingMinutes));
    final total = trainingEndTime!.difference(start).inSeconds;
    final elapsed = now.difference(start).inSeconds;
    return (elapsed / total).clamp(0.0, 1.0);
  }

  bool get trainingComplete {
    if (!isTraining || trainingEndTime == null) return false;
    return DateTime.now().isAfter(trainingEndTime!);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'thaiName': thaiName,
        'gender': gender.index,
        'stats': stats.toJson(),
        'contractCost': contractCost,
        'isHired': isHired,
        'isTraining': isTraining,
        'currentTraining': currentTraining?.index,
        'trainingEndTime': trainingEndTime?.toIso8601String(),
        'trainingMinutes': trainingMinutes,
        'emoji': emoji,
        'personality': personality,
      };

  factory Idol.fromJson(Map<String, dynamic> json) => Idol(
        id: json['id'],
        name: json['name'],
        thaiName: json['thaiName'],
        gender: Gender.values[json['gender']],
        stats: IdolStats.fromJson(json['stats']),
        contractCost: (json['contractCost'] as num).toDouble(),
        isHired: json['isHired'] ?? false,
        isTraining: json['isTraining'] ?? false,
        currentTraining: json['currentTraining'] != null
            ? TrainingType.values[json['currentTraining']]
            : null,
        trainingEndTime: json['trainingEndTime'] != null
            ? DateTime.parse(json['trainingEndTime'])
            : null,
        trainingMinutes: json['trainingMinutes'] ?? 0,
        emoji: json['emoji'] ?? '🌟',
        personality: json['personality'] ?? 'Cheerful',
      );
}

class ContentActivity {
  final String id;
  final String name;
  final String emoji;
  final String description;
  final int fanReward;
  final int moneyReward;
  final int cooldownMinutes;
  final int minMembers;
  DateTime? lastUsed;

  ContentActivity({
    required this.id,
    required this.name,
    required this.emoji,
    required this.description,
    required this.fanReward,
    required this.moneyReward,
    required this.cooldownMinutes,
    required this.minMembers,
    this.lastUsed,
  });

  bool get isAvailable {
    if (lastUsed == null) return true;
    return DateTime.now()
        .isAfter(lastUsed!.add(Duration(minutes: cooldownMinutes)));
  }

  Duration get remainingCooldown {
    if (lastUsed == null) return Duration.zero;
    final endTime = lastUsed!.add(Duration(minutes: cooldownMinutes));
    final remaining = endTime.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  double get cooldownProgress {
    if (lastUsed == null) return 1.0;
    final endTime = lastUsed!.add(Duration(minutes: cooldownMinutes));
    if (DateTime.now().isAfter(endTime)) return 1.0;
    final elapsed = DateTime.now().difference(lastUsed!).inSeconds;
    final total = cooldownMinutes * 60;
    return elapsed / total;
  }
}

class FanGroup {
  String type; // casual, hardcore, fc
  double count;
  double incomePerFan;

  FanGroup({
    required this.type,
    required this.count,
    required this.incomePerFan,
  });
}

class TrendEvent {
  final String style;
  final String emoji;
  final String description;
  final double multiplier;
  final DateTime expiresAt;

  TrendEvent({
    required this.style,
    required this.emoji,
    required this.description,
    required this.multiplier,
    required this.expiresAt,
  });

  bool get isActive => DateTime.now().isBefore(expiresAt);
}

class UpgradeItem {
  final String id;
  final String name;
  final String description;
  final String emoji;
  double cost;
  int level;
  final int maxLevel;
  final double effect;
  final String effectType; // fanIncome, fanGrowth, trainingSpeed

  UpgradeItem({
    required this.id,
    required this.name,
    required this.description,
    required this.emoji,
    required this.cost,
    this.level = 0,
    required this.maxLevel,
    required this.effect,
    required this.effectType,
  });

  bool get isMaxed => level >= maxLevel;

  double get nextCost => cost * pow(1.8, level).toDouble();

  Map<String, dynamic> toJson() => {
        'id': id,
        'level': level,
        'cost': cost,
      };
}
