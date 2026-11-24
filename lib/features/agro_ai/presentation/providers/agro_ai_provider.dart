import 'package:flutter_riverpod/flutter_riverpod.dart';

class AgroAiMessage {
  const AgroAiMessage({
    required this.text,
    required this.isUser,
    required this.timeLabel,
  });

  final String text;
  final bool isUser;
  final String timeLabel;
}

class AgroAiNotifier extends Notifier<List<AgroAiMessage>> {
  @override
  List<AgroAiMessage> build() {
    return const [
      AgroAiMessage(
        text:
            'Halo Sobat LIKA! Saya Digro, asisten pintar agrowisata Malang & Batu. Ada yang bisa saya bantu soal kebun petik apel, cuaca panen, atau belanja hasil bumi hari ini?',
        isUser: false,
        timeLabel: 'Sekarang',
      ),
    ];
  }

  void sendPrompt(String prompt) {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) return;

    final now = TimeOfDayHelper.nowLabel();
    final reply = _generateReply(trimmed.toLowerCase());

    state = [
      ...state,
      AgroAiMessage(text: trimmed, isUser: true, timeLabel: now),
      AgroAiMessage(text: reply, isUser: false, timeLabel: now),
    ];
  }

  String _generateReply(String q) {
    if (q.contains('jam') || q.contains('pagi') || q.contains('waktu')) {
      return 'Tips dari Digro: Waktu terbaik berkunjung ke kebun apel di Batu adalah pukul 07.30 - 10.00 WIB. Buah masih segar, udara sejuk, dan cahaya matahari bagus untuk foto!';
    }
    if (q.contains('kebun') || q.contains('rekomendasi') || q.contains('wisata')) {
      return 'Rekomendasi terpopuler hari ini:\n1. Kebun Apel Cak Ka (Rating 4.9 - Sertifikasi Organik, mulai Rp 25.000)\n2. Kebun Cak Bisma (Edukasi Sayur & Stroberi, Rp 45.000)\n3. Agrowisata Jeruk Madu Pandanrejo.';
    }
    if (q.contains('manalagi') || q.contains('pilih') || q.contains('apel')) {
      return 'Cara memilih Apel Manalagi matang: cari kulit berwarna hijau kekuningan merata, tangkai masih segar, dan aromanya wangi manis saat didekatkan. Di Kebun Cak Ka, pemandu siap membantu memetik langsung!';
    }
    if (q.contains('promo') || q.contains('diskon')) {
      return 'Promo aktif hari ini:\n• Festival Apel & Panen Raya (Kode: PANEN50, diskon s/d 50%)\n• Paket Wisata Keluarga (Kode: KELUARGA30, hemat 30%). Cek langsung di menu Jelajah!';
    }
    return 'Siap Sobat Agro! Untuk informasi "$q", kamu bisa langsung menjelajahi menu Agro Tourism untuk memesan tiket kebun, atau kunjungi Pasar Rakyat untuk komoditas segar langsung dari petani Batu & Malang.';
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

final agroAiProvider = NotifierProvider<AgroAiNotifier, List<AgroAiMessage>>(
  AgroAiNotifier.new,
);
