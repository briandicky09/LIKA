import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/prefs_storage.dart';

class ApelmonReward {
  const ApelmonReward({
    required this.id,
    required this.name,
    required this.rarity,
    required this.xpValue,
    required this.voucherLabel,
  });

  final String id;
  final String name;
  final String rarity;
  final int xpValue;
  final String voucherLabel;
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
    voucherLabel: 'Diskon 10% Jus Apel Batu',
  ),
  ApelmonReward(
    id: 'ap-2',
    name: 'Apelmon Emas Kincir Ria',
    rarity: 'Langka',
    xpValue: 100,
    voucherLabel: 'Gratis Tiket Petik 1 Orang',
  ),
  ApelmonReward(
    id: 'ap-3',
    name: 'Jajanan Keripik Apel',
    rarity: 'Uncommon',
    xpValue: 50,
    voucherLabel: 'Potongan Rp 5.000 Pasar Rakyat',
  ),
];

class GamesNotifier extends Notifier<GameState> {
  @override
  GameState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final level = prefs.getInt(StorageKeys.gameLevel) ?? 12;
    final xp = prefs.getInt(StorageKeys.gameXp) ?? 450;
    final collected = prefs.getInt(StorageKeys.gameCollected) ?? 24;
    return GameState(
      level: level,
      xp: xp,
      collectedCount: collected,
      maxCollection: 50,
      regionName: 'Wilayah Apel Batu',
      discoveredItems: _seedRewards,
      redeemedIds: const {},
    );
  }

  Future<void> catchApelmon({String name = 'Apelmon Emas', int xpGain = 50}) async {
    final nextXp = state.xp + xpGain;
    final levelGain = nextXp >= (state.level * 50) ? 1 : 0;
    final nextLevel = state.level + levelGain;
    final nextCollected =
        (state.collectedCount + 1).clamp(0, state.maxCollection);

    final newReward = ApelmonReward(
      id: 'ap-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      rarity: 'Langka',
      xpValue: xpGain,
      voucherLabel: 'Voucher Panen +$xpGain XP',
    );

    state = state.copyWith(
      level: nextLevel,
      xp: nextXp,
      collectedCount: nextCollected,
      discoveredItems: [newReward, ...state.discoveredItems],
    );

    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(StorageKeys.gameLevel, nextLevel);
    await prefs.setInt(StorageKeys.gameXp, nextXp);
    await prefs.setInt(StorageKeys.gameCollected, nextCollected);
  }

  void redeemReward(String id) {
    final next = Set<String>.from(state.redeemedIds)..add(id);
    state = state.copyWith(redeemedIds: next);
  }
}

final gamesProvider = NotifierProvider<GamesNotifier, GameState>(
  GamesNotifier.new,
);
