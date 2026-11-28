import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/lika_image.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../providers/agro_ai_provider.dart';

/// Mobile-first offline Digro (Agro AI) assistant screen.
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
          duration: AppMotion.durationOrZero(context, AppMotion.fast),
          curve: AppMotion.easeOut,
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
    final ok = await AppDialog.confirm(
      context,
      title: 'Hapus Percakapan?',
      message:
          'Riwayat obrolan dengan Digro akan dikembalikan ke pesan awal.',
      confirmLabel: 'Hapus',
      isDestructive: true,
      icon: LucideIcons.trash2,
    );
    if (ok) {
      await ref.read(agroAiProvider.notifier).clearConversation();
    }
  }

  @override
  Widget build(BuildContext context) {
    final aiState = ref.watch(agroAiProvider);
    final messages = aiState.messages;
    final reduceMotion = AppMotion.reduceMotion(context);
    final screenW = MediaQuery.sizeOf(context).width;
    final bubbleMaxW =
        screenW >= AppBreakpoints.tablet ? 460.0 : screenW * 0.78;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        titleSpacing: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LikaAssetImage(
              asset: AppAssets.agroAiAvatar,
              width: 34,
              height: 34,
              borderRadius: 12,
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Digro AI', style: AppTypography.headingSm),
                  Text(
                    'Asisten Cerdas Offline',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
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
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              controller: _scrollCtrl,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(vertical: 14),
              itemCount: messages.length + 1 + (aiState.isTyping ? 1 : 0),
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return ResponsiveContent(
                    child: LikaCard(
                      color: AppColors.tileGreenBg,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.sparkles,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Digro siap menjawab info kebun apel Batu, jadwal petik buah, hingga produk UMKM secara offline.',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final msgIndex = index - 1;
                if (aiState.isTyping && msgIndex == messages.length) {
                  return ResponsiveContent(
                    child: Align(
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
                    ),
                  );
                }

                final m = messages[msgIndex];
                final bubble = Align(
                  alignment:
                      m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(maxWidth: bubbleMaxW),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: m.isUser ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(m.isUser ? 18 : 6),
                        bottomRight: Radius.circular(m.isUser ? 6 : 18),
                      ),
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
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          m.timeLabel,
                          style: AppTypography.caption.copyWith(
                            fontSize: 10,
                            color: m.isUser
                                ? Colors.white.withValues(alpha: 0.78)
                                : AppColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                );

                return ResponsiveContent(
                  child: reduceMotion
                      ? bubble
                      : TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: AppMotion.fast,
                          builder: (context, opacity, child) =>
                              Opacity(opacity: opacity, child: child),
                          child: bubble,
                        ),
                );
              },
            ),
          ),

          // Suggested Prompt Chips
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _quickPrompts.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) => ActionChip(
                  label: Text(_quickPrompts[index]),
                  backgroundColor: AppColors.tileGreenBg,
                  side: BorderSide.none,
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
          ),

          // Sticky Keyboard-Aware Composer
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.borderHairline)),
            ),
            child: SafeArea(
              top: false,
              child: ResponsiveContent(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: 'Tanya Digro tentang kebun atau buah...',
                          border: OutlineInputBorder(
                            borderRadius: AppRadii.pillRadius,
                            borderSide: const BorderSide(
                              color: AppColors.borderSubtle,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: AppRadii.pillRadius,
                            borderSide: const BorderSide(
                              color: AppColors.borderSubtle,
                            ),
                          ),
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
          ),
        ],
      ),
    );
  }
}
