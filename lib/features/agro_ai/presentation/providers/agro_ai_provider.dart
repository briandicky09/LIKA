import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/storage/prefs_storage.dart';

class AgroAiMessage {
  const AgroAiMessage({
    required this.text,
    required this.isUser,
    required this.timeLabel,
  });

  final String text;
  final bool isUser;
  final String timeLabel;

  Map<String, dynamic> toJson() => {
        'text': text,
        'isUser': isUser,
        'timeLabel': timeLabel,
      };

  factory AgroAiMessage.fromJson(Map<String, dynamic> json) => AgroAiMessage(
        text: json['text'] as String? ?? '',
        isUser: json['isUser'] as bool? ?? false,
        timeLabel: json['timeLabel'] as String? ?? 'Sekarang',
      );
}

class AgroAiState {
  const AgroAiState({required this.messages, this.isTyping = false});

  final List<AgroAiMessage> messages;
  final bool isTyping;

  AgroAiState copyWith({List<AgroAiMessage>? messages, bool? isTyping}) {
    return AgroAiState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
    );
  }
}

const AgroAiMessage _welcomeMessage = AgroAiMessage(
  text:
      'Halo Sobat LIKA! Saya Digro, asisten pintar agrowisata offline untuk Malang & Batu. Tanyakan soal rekomendasi kebun apel, jam petik terbaik, varietas apel, promo, UMKM lokal, atau informasi Kusuma Agro!',
  isUser: false,
  timeLabel: 'Asisten Offline',
);

class AgroAiNotifier extends Notifier<AgroAiState> {
  @override
  AgroAiState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(StorageKeys.agroAiMessagesJson);
    if (raw == null || raw.isEmpty) {
      return const AgroAiState(messages: [_welcomeMessage]);
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final parsed = list
          .whereType<Map<String, dynamic>>()
          .map(AgroAiMessage.fromJson)
          .where((m) => m.text.isNotEmpty)
          .toList();
      return AgroAiState(
        messages: parsed.isEmpty ? const [_welcomeMessage] : parsed,
      );
    } catch (_) {
      return const AgroAiState(messages: [_welcomeMessage]);
    }
  }

  Future<void> _persist(List<AgroAiMessage> msgs) async {
    await ref.read(sharedPreferencesProvider).setString(
          StorageKeys.agroAiMessagesJson,
          jsonEncode(msgs.map((m) => m.toJson()).toList()),
        );
  }

  Future<void> sendPrompt(String prompt, {bool simulateDelay = true}) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return;

    final now = TimeOfDayHelper.nowLabel();
    final withUser = [
      ...state.messages,
      AgroAiMessage(text: trimmed, isUser: true, timeLabel: now),
    ];
    state = state.copyWith(messages: withUser, isTyping: simulateDelay);

    if (simulateDelay) {
      await Future<void>.delayed(const Duration(milliseconds: 260));
    }

    final reply = generateOfflineReply(trimmed.toLowerCase());
    final updated = [
      ...withUser,
      AgroAiMessage(text: reply, isUser: false, timeLabel: now),
    ];
    state = AgroAiState(messages: updated, isTyping: false);
    await _persist(updated);
  }

  Future<void> clearConversation() async {
    const initial = [_welcomeMessage];
    state = const AgroAiState(messages: initial, isTyping: false);
    await ref
        .read(sharedPreferencesProvider)
        .remove(StorageKeys.agroAiMessagesJson);
  }

  /// Deterministic offline keyword responder covering all Kusuma Agro topics.
  static String generateOfflineReply(String q) {
    if (q.contains('jam') ||
        q.contains('pagi') ||
        q.contains('waktu') ||
        q.contains('cuaca') ||
        q.contains('kapan')) {
      return 'Tips dari Digro: Waktu terbaik berkunjung ke kebun apel di Kota Batu adalah pukul 07.30 - 10.00 WIB. Udara pegunungan masih sejuk, buah segar berembun, dan cahaya pagi ideal untuk berfoto!';
    }
    if (q.contains('varietas') ||
        q.contains('jenis') ||
        q.contains('manalagi') ||
        q.contains('anna') ||
        q.contains('rome') ||
        q.contains('pilih')) {
      return 'Varietas Apel Khas Batu:\n• Apel Manalagi: manis harum, renyah, warna hijau kekuningan — favorit untuk dimakan langsung.\n• Apel Anna: manis-asam segar dengan semburat merah.\n• Apel Rome Beauty: hijau kemerahan, cocok untuk jus & keripik apel.';
    }
    if (q.contains('kebun') ||
        q.contains('rekomendasi') ||
        q.contains('cak ka') ||
        q.contains('bisma')) {
      return 'Rekomendasi kebun populer di LIKA:\n1. Kebun Apel Cak Ka (Rating 4.9 • Sertifikasi Organik • mulai Rp 25.000)\n2. Kebun Cak Bisma Bumiaji (Rating 4.8 • Sayur & Stroberi • Rp 45.000)\n3. Agrowisata Jeruk Madu Pandanrejo (Rating 4.7 • Rp 30.000).';
    }
    if (q.contains('promo') ||
        q.contains('diskon') ||
        q.contains('voucher') ||
        q.contains('hemat') ||
        q.contains('kode')) {
      return 'Promo aktif di mode offline:\n• Festival Apel & Panen Raya (Kode: PANEN50, diskon s/d 50%)\n• Paket Wisata Keluarga (Kode: KELUARGA30, hemat 30%)\n• Gratis Ongkir Pasar Rakyat (Kode: ONGKIRAGRO). Klaim langsung di menu Jelajah!';
    }
    if (q.contains('umkm') ||
        q.contains('pasar') ||
        q.contains('petani') ||
        q.contains('komoditas') ||
        q.contains('stroberi') ||
        q.contains('sayur') ||
        q.contains('oleh')) {
      return 'Di Pasar Rakyat LIKA, kamu bisa mendukung langsung petani & UMKM Desa Bumiaji: Apel Batu (IDR 30.000/kg), Sayur Segar Organik (IDR 5.000), Stroberi Batu (IDR 50.000), dan Jeruk Madu Malang (IDR 24.000).';
    }
    if (q.contains('wisata') ||
        q.contains('tiket') ||
        q.contains('harga') ||
        q.contains('fasilitas') ||
        q.contains('keluarga')) {
      return 'Paket wisata kebun di LIKA mulai Rp 25.000/orang sudah termasuk pemandu lokal, keranjang bambu, welcome drink jus apel segar, serta edukasi petik buah. Cocok untuk wisata keluarga!';
    }
    if (q.contains('lika') ||
        q.contains('kusuma') ||
        q.contains('bumiaji') ||
        q.contains('donasi') ||
        q.contains('game') ||
        q.contains('apelmon')) {
      return 'LIKA (Layanan Interaktif Kusuma Agro) menghubungkan wisatawan dengan petani Desa Bumiaji & Kota Batu melalui Agro Tourism, Pasar Rakyat, Game tangkap Apelmon berhadiah voucher, serta program Donasi Petani Apel.';
    }
    return 'Siap Sobat Agro! Saya (Digro Offline) bisa membantu seputar rekomendasi kebun apel Batu, jam petik terbaik, varietas Apel Manalagi/Anna/Rome Beauty, info wisata, produk UMKM Pasar Rakyat, dan promo aktif. Coba ketuk chip pertanyaan cepat di bawah ya!';
  }
}

abstract final class TimeOfDayHelper {
  static String nowLabel() {
    final dt = DateTime.now();
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

final agroAiProvider = NotifierProvider<AgroAiNotifier, AgroAiState>(
  AgroAiNotifier.new,
);
