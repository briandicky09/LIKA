import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../providers/agro_ai_provider.dart';

/// Interactive Digro (Agro AI) assistant screen.
class AgroAiScreen extends ConsumerStatefulWidget {
  const AgroAiScreen({super.key});

  @override
  ConsumerState<AgroAiScreen> createState() => _AgroAiScreenState();
}

class _AgroAiScreenState extends ConsumerState<AgroAiScreen> {
  final _ctrl = TextEditingController();

  static const List<String> _quickPrompts = [
    'Jam terbaik petik apel?',
    'Rekomendasi kebun di Batu',
    'Tips pilih apel Manalagi',
    'Promo hari ini',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _send([String? text]) {
    final msg = text ?? _ctrl.text;
    if (msg.trim().isEmpty) return;
    ref.read(agroAiProvider.notifier).sendPrompt(msg);
    if (text == null) _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(agroAiProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: const AssetImage(AppAssets.agroAiAvatar),
            ),
            const SizedBox(width: 10),
            const Text('Agro AI • Digro'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final m = messages[index];
                return Align(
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
                            color: m.isUser ? Colors.white : AppColors.inkPrimary,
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
                );
              },
            ),
          ),
          SizedBox(
            height: 42,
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
                onPressed: () => _send(_quickPrompts[index]),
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
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Tanya Digro tentang kebun atau buah...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primary,
                    child: IconButton(
                      onPressed: _send,
                      icon: const Icon(Icons.send_rounded, color: Colors.white),
                    ),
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
