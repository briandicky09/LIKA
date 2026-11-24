import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/prefs_storage.dart';

class ApelmonReward {
  const ApelmonReward({
    required this.id,
    required this.name,
    required this.rarity,
    required this.xpValue,
    required this.xpCost,
    required this.voucherLabel,
  });

  final String id;
  final String name;
  final String rarity;
  final int xpValue;
  final int xpCost;
  final String voucherLabel;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'rarity': rarity,
        'xpValue': xpValue,
        'xpCost': xpCost,
        'voucherLabel': voucherLabel,
      };

  factory ApelmonReward.fromJson(Map<String, dynamic> json) => ApelmonReward(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? 'Apelmon',
        rarity: json['rarity'] as String? ?? 'Common',
        xpValue: json['xpValue'] as int? ?? 35,
        xpCost: json['xpCost'] as int? ?? 50,
        voucherLabel: json['voucherLabel'] as String? ?? 'Voucher Panen',
      );
}

class RedeemResult {
  const RedeemResult({required this.success, required this.message});

  final bool success;
  final String message;
}

class GameState {
  const GameState({
    required this.level,
    required this.xp,
    required this.collectedCount,
    required this.maxCollection,
    required this.regionName,
    required this.discoveredItems,
    required this.redeemedIds,
  });

  final int level;
  final int xp;
  final int collectedCount;
  final int maxCollection;
  final String regionName;
  final List<ApelmonReward> discoveredItems;
  final Set<String> redeemedIds;

  double get progressRatio => (collectedCount / maxCollection).clamp(0.0, 1.0);

  int get nextLevelThreshold => level * 50;

  GameState copyWith({
    int? level,
    int? xp,
    int? collectedCount,
    List<ApelmonReward>? discoveredItems,
    Set<String>? redeemedIds,
  }) {
    return GameState(
      level: level ?? this.level,
      xp: xp ?? this.xp,
      collectedCount: collectedCount ?? this.collectedCount,
      maxCollection: maxCollection,
      regionName: regionName,
      discoveredItems: discoveredItems ?? this.discoveredItems,
      redeemedIds: redeemedIds ?? this.redeemedIds,
    );
  }
}

const List<ApelmonReward> _seedRewards = [
  ApelmonReward(
    id: 'ap-1',
    name: 'Apelmon Manalagi',
    rarity: 'Common',
    xpValue: 35,
    xpCost: 50,
    voucherLabel: 'Diskon 10% Jus Apel Batu',
  ),
  ApelmonReward(
    id: 'ap-2',
    name: 'Apelmon Emas Kincir Ria',
    rarity: 'Langka',
    xpValue: 100,
    xpCost: 150,
    voucherLabel: 'Gratis Tiket Petik 1 Orang',
  ),
  ApelmonReward(
    id: 'ap-3',
    name: 'Jajanan Keripik Apel',
    rarity: 'Uncommon',
    xpValue: 50,
    xpCost: 75,
    voucherLabel: 'Potongan Rp 5.000 Pasar Rakyat',
  ),
];

class GamesNotifier extends Notifier<GameState> {
  static const int _initialLevel = 12;
  static const int _initialXp = 450;
  static const int _initialCollected = 24;

  @override
  GameState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final level = prefs.getInt(StorageKeys.gameLevel) ?? _initialLevel;
    final xp = prefs.getInt(StorageKeys.gameXp) ?? _initialXp;
    final collected =
        prefs.getInt(StorageKeys.gameCollected) ?? _initialCollected;
    final redeemed =
        (prefs.getStringList(StorageKeys.gameRedeemedIds) ?? []).toSet();
    final items = _decodeRewards(prefs.getString(StorageKeys.gameRewardsJson));

    return GameState(
      level: level,
      xp: xp,
      collectedCount: collected,
      maxCollection: 50,
      regionName: 'Wilayah Apel Batu',
      discoveredItems: items,
      redeemedIds: redeemed,
    );
  }

  List<ApelmonReward> _decodeRewards(String? raw) {
    if (raw == null || raw.isEmpty) return _seedRewards;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final parsed = decoded
          .whereType<Map<String, dynamic>>()
          .map(ApelmonReward.fromJson)
          .where((e) => e.id.isNotEmpty)
          .toList();
      return parsed.isEmpty ? _seedRewards : parsed;
    } catch (_) {
      return _seedRewards;
    }
  }

  int _calculateLevel(int totalXp) {
    // Consistent level calculation anchored to initial lvl 12 at 450 XP (+1 lvl per 100 XP)
    final gained = (totalXp - _initialXp).clamp(0, 100000) ~/ 100;
    return _initialLevel + gained;
  }

  Future<void> _persistState(GameState s) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(StorageKeys.gameLevel, s.level);
    await prefs.setInt(StorageKeys.gameXp, s.xp);
    await prefs.setInt(StorageKeys.gameCollected, s.collectedCount);
    await prefs.setStringList(
      StorageKeys.gameRedeemedIds,
      s.redeemedIds.toList(),
    );
    await prefs.setString(
      StorageKeys.gameRewardsJson,
      jsonEncode(s.discoveredItems.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> catchApelmon({
    String name = 'Apelmon Emas',
    String rarity = 'Langka',
    int xpGain = 50,
  }) async {
    final nextXp = state.xp + xpGain;
    final nextLevel = _calculateLevel(nextXp);
    final nextCollected =
        (state.collectedCount + 1).clamp(0, state.maxCollection);

    final newReward = ApelmonReward(
      id: 'ap-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      rarity: rarity,
      xpValue: xpGain,
      xpCost: xpGain + 25,
      voucherLabel: 'Voucher Panen +$xpGain XP',
    );

    final next = state.copyWith(
      level: nextLevel,
      xp: nextXp,
      collectedCount: nextCollected,
      discoveredItems: [newReward, ...state.discoveredItems],
    );
    state = next;
    await _persistState(next);
  }

  Future<RedeemResult> redeemReward(String id) async {
    if (state.redeemedIds.contains(id)) {
      return const RedeemResult(
        success: false,
        message: 'Voucher ini sudah pernah ditukar sebelumnya.',
      );
    }

    final item = state.discoveredItems.firstWhere(
      (e) => e.id == id,
      orElse: () => const ApelmonReward(
        id: '',
        name: '',
        rarity: '',
        xpValue: 0,
        xpCost: 0,
        voucherLabel: '',
      ),
    );
    if (item.id.isEmpty) {
      return const RedeemResult(
        success: false,
        message: 'Hadiah tidak ditemukan.',
      );
    }

    if (state.xp < item.xpCost) {
      return RedeemResult(
        success: false,
        message:
            'XP kamu belum cukup (butuh ${item.xpCost} XP, tersedia ${state.xp} XP).',
      );
    }

    final nextXp = state.xp - item.xpCost;
    final nextRedeemed = Set<String>.from(state.redeemedIds)..add(id);
    final next = state.copyWith(
      xp: nextXp,
      level: _calculateLevel(nextXp),
      redeemedIds: nextRedeemed,
    );
    state = next;
    await _persistState(next);

    return RedeemResult(
      success: true,
      message:
          '${item.voucherLabel} berhasil ditukar (-${item.xpCost} XP)!',
    );
  }

  Future<void> resetGameProgress() async {
    const reset = GameState(
      level: _initialLevel,
      xp: _initialXp,
      collectedCount: _initialCollected,
      maxCollection: 50,
      regionName: 'Wilayah Apel Batu',
      discoveredItems: _seedRewards,
      redeemedIds: {},
    );
    state = reset;
    await _persistState(reset);
  }
}

final gamesProvider = NotifierProvider<GamesNotifier, GameState>(
  GamesNotifier.new,
);
