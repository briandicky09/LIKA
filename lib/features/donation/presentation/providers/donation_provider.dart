import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/prefs_storage.dart';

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
  });

  final String title;
  final String description;
  final int raisedAmount;
  final int targetAmount;
  final int selectedNominal;
  final String selectedMethod;
  final bool showName;
  final bool anonymous;

  int get percentCollected =>
      ((raisedAmount / targetAmount) * 100).round().clamp(0, 100);

  double get progressRatio => (raisedAmount / targetAmount).clamp(0.0, 1.0);

  DonationState copyWith({
    int? raisedAmount,
    int? selectedNominal,
    String? selectedMethod,
    bool? showName,
    bool? anonymous,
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
    );
  }
}

class DonationNotifier extends Notifier<DonationState> {
  @override
  DonationState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedRaised = prefs.getInt(StorageKeys.donationRaised) ?? 12450000;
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
    );
  }

  void selectNominal(int amount) {
    state = state.copyWith(selectedNominal: amount);
  }

  void selectMethod(String method) {
    state = state.copyWith(selectedMethod: method);
  }

  void setShowName(bool value) {
    state = state.copyWith(showName: value, anonymous: value ? false : state.anonymous);
  }

  void setAnonymous(bool value) {
    state = state.copyWith(anonymous: value, showName: value ? false : state.showName);
  }

  Future<void> donate(int amount) async {
    final next = state.raisedAmount + amount;
    state = state.copyWith(raisedAmount: next);
    await ref
        .read(sharedPreferencesProvider)
        .setInt(StorageKeys.donationRaised, next);
  }
}

final donationProvider = NotifierProvider<DonationNotifier, DonationState>(
  DonationNotifier.new,
);
