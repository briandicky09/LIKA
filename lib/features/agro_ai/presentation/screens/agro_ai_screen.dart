import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/lika_button.dart';
import '../providers/agro_ai_provider.dart';

/// Interactive offline Digro (Agro AI) assistant screen.
class AgroAiScreen extends ConsumerStatefulWidget {
  const AgroAiScreen({super.key});

  @override
  ConsumerState<AgroAiScreen> createState() => _AgroAiScreenState();
}

class _AgroAiScreenState extends ConsumerState<AgroAiScreen> {
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  static const List<String> _quickPrompts = [
    'Rekomendasi kebun di Batu',
    'Jam terbaik petik apel?',
    'Varietas apel Manalagi',
    'Info wisata & tiket',
    'Produk UMKM Pasar Rakyat',
    'Promo hari ini',
    'Tentang LIKA Kusuma Agro',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send([String? preset]) async {
    final msg = (preset ?? _ctrl.text).trim();
    if (msg.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ketik pertanyaan untuk Digro terlebih dahulu.'),
        ),
      );
      return;
    }
    if (preset == null) _ctrl.clear();
    _scrollToBottom();
    await ref.read(agroAiProvider.notifier).sendPrompt(msg);
    if (mounted) _scrollToBottom();
  }

  Future<void> _confirmClear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Percakapan?'),
        content: const Text(
          'Riwayat obrolan dengan Digro akan dikembalikan ke pesan awal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Hapus',
              style: TextStyle(color: AppColors.dangerText),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(agroAiProvider.notifier).clearConversation();
    }
  }

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(agroAiProvider);
    final messages = aiState.messages;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 16,
              backgroundImage: AssetImage(AppAssets.agroAiAvatar),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Agro AI • Digro', style: AppTypography.headingSm),
                Text(
                  'Asisten Cerdas Offline',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Hapus percakapan',
            icon: const Icon(LucideIcons.trash2, color: AppColors.dangerText),
            onPressed: _confirmClear,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length + (aiState.isTyping ? 1 : 0),
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (aiState.isTyping && index == messages.length) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderHairline),
                      ),
                      child: Text(
                        'Digro sedang menyiapkan jawaban...',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.primary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  );
                }

                final m = messages[index];
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 220),
                  builder: (context, opacity, child) =>
                      Opacity(opacity: opacity, child: child),
                  child: Align(
                    alignment:
                        m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.78,
                      ),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: m.isUser ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: m.isUser
                            ? null
                            : Border.all(color: AppColors.borderHairline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m.text,
                            style: AppTypography.bodySm.copyWith(
                              color:
                                  m.isUser ? Colors.white : AppColors.inkPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            m.timeLabel,
                            style: AppTypography.caption.copyWith(
                              fontSize: 10,
                              color: m.isUser
                                  ? Colors.white.withValues(alpha: 0.75)
                                  : AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _quickPrompts.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) => ActionChip(
                label: Text(_quickPrompts[index]),
                backgroundColor: AppColors.tileGreenBg,
                labelStyle: AppTypography.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
                onPressed: aiState.isTyping
                    ? null
                    : () => _send(_quickPrompts[index]),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Tanya Digro tentang kebun atau buah...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  LikaIconButton(
                    icon: Icons.send_rounded,
                    tooltip: 'Kirim pertanyaan',
                    style: LikaIconButtonStyle.tinted,
                    iconColor: AppColors.primary,
                    onPressed: aiState.isTyping ? null : () => _send(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
