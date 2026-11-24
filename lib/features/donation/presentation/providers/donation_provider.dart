import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/prefs_storage.dart';

class DonationRecord {
  const DonationRecord({
    required this.donorLabel,
    required this.amount,
    required this.method,
    required this.timeLabel,
  });

  final String donorLabel;
  final int amount;
  final String method;
  final String timeLabel;

  Map<String, dynamic> toJson() => {
        'donorLabel': donorLabel,
        'amount': amount,
        'method': method,
        'timeLabel': timeLabel,
      };

  factory DonationRecord.fromJson(Map<String, dynamic> json) => DonationRecord(
        donorLabel: json['donorLabel'] as String? ?? 'Sobat Agro',
        amount: json['amount'] as int? ?? 0,
        method: json['method'] as String? ?? 'E-wallet',
        timeLabel: json['timeLabel'] as String? ?? 'Baru saja',
      );
}

class DonationState {
  const DonationState({
    required this.title,
    required this.description,
    required this.raisedAmount,
    required this.targetAmount,
    required this.selectedNominal,
    required this.selectedMethod,
    required this.showName,
    required this.anonymous,
    this.history = const [],
  });

  final String title;
  final String description;
  final int raisedAmount;
  final int targetAmount;
  final int selectedNominal;
  final String selectedMethod;
  final bool showName;
  final bool anonymous;
  final List<DonationRecord> history;

  int get percentCollected =>
      ((raisedAmount / targetAmount) * 100).round().clamp(0, 100);

  double get progressRatio => (raisedAmount / targetAmount).clamp(0.0, 1.0);

  DonationState copyWith({
    int? raisedAmount,
    int? selectedNominal,
    String? selectedMethod,
    bool? showName,
    bool? anonymous,
    List<DonationRecord>? history,
  }) {
    return DonationState(
      title: title,
      description: description,
      raisedAmount: raisedAmount ?? this.raisedAmount,
      targetAmount: targetAmount,
      selectedNominal: selectedNominal ?? this.selectedNominal,
      selectedMethod: selectedMethod ?? this.selectedMethod,
      showName: showName ?? this.showName,
      anonymous: anonymous ?? this.anonymous,
      history: history ?? this.history,
    );
  }
}

class DonationNotifier extends Notifier<DonationState> {
  static const int minDonationAmount = 5000;

  @override
  DonationState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedRaised = prefs.getInt(StorageKeys.donationRaised) ?? 12450000;
    final history = _decodeHistory(
      prefs.getString(StorageKeys.donationHistoryJson),
    );
    return DonationState(
      title: 'Program Bantuan Petani Apel',
      description:
          'Membantu peremajaan bibit dan pupuk organik untuk menjaga kualitas apel Manalagi yang legendaris.',
      raisedAmount: savedRaised,
      targetAmount: 20000000,
      selectedNominal: 25000,
      selectedMethod: 'E-wallet',
      showName: true,
      anonymous: false,
      history: history,
    );
  }

  List<DonationRecord> _decodeHistory(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(DonationRecord.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  void selectNominal(int amount) {
    state = state.copyWith(selectedNominal: amount);
  }

  void selectMethod(String method) {
    state = state.copyWith(selectedMethod: method);
  }

  void setShowName(bool value) {
    state = state.copyWith(showName: value, anonymous: !value);
  }

  void setAnonymous(bool value) {
    state = state.copyWith(anonymous: value, showName: !value);
  }

  Future<bool> donate(int amount, {String donorName = 'Sobat Agro'}) async {
    if (amount < minDonationAmount) return false;

    final nextRaised = state.raisedAmount + amount;
    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    final record = DonationRecord(
      donorLabel: state.anonymous ? 'Hamba Agro (Anonim)' : donorName,
      amount: amount,
      method: state.selectedMethod,
      timeLabel: 'Simulasi Offline • $timeStr',
    );
    final nextHistory = [record, ...state.history];

    state = state.copyWith(raisedAmount: nextRaised, history: nextHistory);
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(StorageKeys.donationRaised, nextRaised);
    await prefs.setString(
      StorageKeys.donationHistoryJson,
      jsonEncode(nextHistory.map((e) => e.toJson()).toList()),
    );
    return true;
  }
}

final donationProvider = NotifierProvider<DonationNotifier, DonationState>(
  DonationNotifier.new,
);
