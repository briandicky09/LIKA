import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/lika_image.dart';
import '../../../../core/widgets/lika_logo.dart';
import '../../../../core/widgets/offline_aware_map.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/games_provider.dart';

/// Overflow-proof, mobile-first Games Hub screen supporting 320x568 through tablets.
class GamesHomeScreen extends ConsumerWidget {
  const GamesHomeScreen({super.key});

  void _openSettingsSheet(BuildContext context, WidgetRef ref, GameState game) {
    AppBottomSheet.show<void>(
      context,
      title: 'Pengaturan Game Petualangan',
      subtitle: 'Level ${game.level} (${game.xp} XP)',
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LikaCard(
            color: AppColors.tileGreenBg,
            padding: const EdgeInsets.all(14),
            child: Text(
              'Koleksi ${game.collectedCount}/${game.maxCollection}. Semua progres dan voucher game tersimpan otomatis secara offline di perangkat.',
              style: AppTypography.bodySm.copyWith(color: AppColors.primary),
            ),
          ),
          const SizedBox(height: 16),
          LikaButton(
            label: 'Buka Peta Arena',
            variant: LikaButtonVariant.secondary,
            icon: LucideIcons.map,
            onPressed: () {
              Navigator.of(ctx).pop();
              context.push(RoutePaths.gamesArena);
            },
          ),
          const SizedBox(height: 10),
          LikaButton(
            label: 'Reset Progres Game',
            variant: LikaButtonVariant.destructive,
            icon: LucideIcons.rotateCcw,
            onPressed: () async {
              final ok = await AppDialog.confirm(
                ctx,
                title: 'Reset Progres Game?',
                message:
                    'Level, XP, dan voucher game yang sudah ditukar akan dikembalikan ke status awal.',
                confirmLabel: 'Reset',
                isDestructive: true,
                icon: LucideIcons.rotateCcw,
              );
              if (ok) {
                await ref.read(gamesProvider.notifier).resetGameProgress();
                if (ctx.mounted) Navigator.of(ctx).pop();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Progres game berhasil direset.'),
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gamesProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Petualangan Apelmon'),
        actions: [
          IconButton(
            tooltip: 'Keranjang Hadiah & Voucher',
            icon: const Icon(LucideIcons.trophy, color: AppColors.primary),
            onPressed: () => context.push(RoutePaths.gamesBasket),
          ),
          IconButton(
            tooltip: 'Pengaturan Game',
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => _openSettingsSheet(context, ref, game),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Orchard Hero Card with Dark Gradient Scrim
                ClipRRect(
                  borderRadius: AppRadii.cardRadius,
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(AppAssets.gameOrchardBg, fit: BoxFit.cover),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.25),
                                Colors.black.withValues(alpha: 0.72),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const CircleAvatar(
                                    radius: 18,
                                    backgroundImage: AssetImage(
                                      AppAssets.avatarAnanda,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'LVL ${game.level} • ${game.xp} XP',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.label.copyWith(
                                            color: Colors.white,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                        Text(
                                          game.regionName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.caption.copyWith(
                                            color: Colors.white.withValues(
                                              alpha: 0.88,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const StatusBadge(
                                    label: 'ARENA AKTIF',
                                    backgroundColor: AppColors.accentAmber,
                                    textColor: AppColors.inkPrimary,
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ada Apel Emas Langka di Kebun Batu!',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.headingMd.copyWith(
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Tangkap Apelmon dan tukar XP menjadi voucher agrowisata.',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.caption.copyWith(
                                      color: Colors.white.withValues(
                                        alpha: 0.9,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Koleksi Apel Progress Card
                LikaCard(
                  onTap: () => context.push(RoutePaths.gamesArena),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            LucideIcons.leaf,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Koleksi Apelmon',
                              style: AppTypography.label.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          Text(
                            '${game.collectedCount}/${game.maxCollection}',
                            style: AppTypography.label,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: AppRadii.pillRadius,
                        child: LinearProgressIndicator(
                          value: game.progressRatio,
                          minHeight: 8,
                          backgroundColor: AppColors.surfaceMuted,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primaryBright,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ketuk untuk melihat peta petualangan kebun Kota Batu',
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Mascot Hint Bubble
                LikaCard(
                  color: AppColors.tileGreenBg,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      const LikaLogo(
                        variant: LikaLogoVariant.symbol,
                        height: 48,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Psst! Ada 3 Apelmon & 2 Voucher Jajanan di sekitar kebun apel Bumiaji!',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Game Mode Cards
                Row(
                  children: [
                    Expanded(
                      child: LikaCard(
                        padding: const EdgeInsets.all(14),
                        onTap: () => context.push(RoutePaths.gamesArena),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.tileGreenBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                LucideIcons.mapPin,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text('Peta Arena', style: AppTypography.headingSm),
                            const SizedBox(height: 2),
                            Text(
                              'Jelajahi lokasi kebun',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LikaCard(
                        padding: const EdgeInsets.all(14),
                        onTap: () => context.push(RoutePaths.gamesBasket),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.tileOrangeBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                LucideIcons.trophy,
                                color: AppColors.accentOrange,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text('Hadiah XP', style: AppTypography.headingSm),
                            const SizedBox(height: 2),
                            Text(
                              'Tukar jadi voucher',
                              style: AppTypography.caption,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                SafeArea(
                  top: false,
                  child: LikaButton(
                    label: 'TANGKAP APELMON',
                    icon: Icons.gps_fixed_rounded,
                    isPill: true,
                    onPressed: () => context.push(RoutePaths.gamesCatch),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Maps Game Arena with OfflineAwareMap and quick jump to Catch screen.
class GameArenaScreen extends StatelessWidget {
  const GameArenaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maps Game Arena')),
      body: Stack(
        children: [
          OfflineAwareMap(
            initialCenter: const LatLng(-7.8614, 112.5292),
            initialZoom: 14.2,
            offlineLabel: 'Arena Petualangan Offline • Batu',
            markers: [
              Marker(
                point: const LatLng(-7.8614, 112.5292),
                width: 50,
                height: 50,
                child: GestureDetector(
                  onTap: () => context.push(RoutePaths.gamesCatch),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primaryBright,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const Icon(
                      LucideIcons.apple,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
              Marker(
                point: const LatLng(-7.8648, 112.5245),
                width: 50,
                height: 50,
                child: GestureDetector(
                  onTap: () => context.push(RoutePaths.gamesCatch),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.accentAmber,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const Icon(
                      LucideIcons.sparkles,
                      color: AppColors.inkPrimary,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 20,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppBreakpoints.maxContentWidth,
                  ),
                  child: LikaCard(
                    child: Row(
                      children: [
                        const LikaLogo(
                          variant: LikaLogoVariant.symbol,
                          height: 44,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Titik Apelmon Terdeteksi',
                                style: AppTypography.headingSm,
                              ),
                              Text(
                                'Ketuk tombol untuk mulai menangkap (+XP).',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        LikaButton(
                          label: 'Tangkap',
                          size: LikaButtonSize.compact,
                          isFullWidth: false,
                          onPressed: () => context.push(RoutePaths.gamesCatch),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive Catch Apelmon mini-game with scrollable adaptive layout (zero 320dp overflow).
class CatchApelmonScreen extends ConsumerStatefulWidget {
  const CatchApelmonScreen({super.key});

  @override
  ConsumerState<CatchApelmonScreen> createState() => _CatchApelmonScreenState();
}

class _CatchApelmonScreenState extends ConsumerState<CatchApelmonScreen> {
  static const List<({String name, String rarity, int xp})> _targets = [
    (name: 'Apelmon Emas Manalagi', rarity: 'Langka', xp: 50),
    (name: 'Apelmon Segar Bumiaji', rarity: 'Common', xp: 35),
    (name: 'Apelmon Raja Arjuno', rarity: 'Epik', xp: 80),
  ];

  int _targetIdx = 0;
  bool _caught = false;

  Future<void> _catch() async {
    final t = _targets[_targetIdx];
    await ref.read(gamesProvider.notifier).catchApelmon(
          name: t.name,
          rarity: t.rarity,
          xpGain: t.xp,
        );
    if (!mounted) return;
    setState(() => _caught = true);
  }

  void _nextWild() {
    setState(() {
      _caught = false;
      _targetIdx = (_targetIdx + 1) % _targets.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final target = _targets[_targetIdx];
    final game = ref.watch(gamesProvider);
    final animDuration = AppMotion.durationOrZero(context, AppMotion.normal);
    final screenH = MediaQuery.sizeOf(context).height;
    final mascotSize = (screenH * 0.24).clamp(132.0, 200.0);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('Tangkap Apelmon')),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 32,
              ),
              child: ResponsiveContent(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    StatusBadge(
                      label:
                          '${target.rarity.toUpperCase()} • LVL ${game.level} (${game.xp} XP)',
                      backgroundColor: AppColors.tileGreenBg,
                      textColor: AppColors.primary,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Column(
                        children: [
                          AnimatedScale(
                            scale: _caught ? 0.9 : 1.0,
                            duration: animDuration,
                            curve: AppMotion.emphasized,
                            child: Container(
                              width: mascotSize + 24,
                              height: mascotSize + 24,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _caught
                                      ? AppColors.primaryBright
                                      : AppColors.borderSubtle,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.1),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: LikaAssetImage(
                                asset: AppAssets.mascotLika,
                                borderRadius: 999,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            _caught
                                ? 'Berhasil Ditangkap! +${target.xp} XP'
                                : target.name,
                            style: AppTypography.headingLg,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _caught
                                ? 'Koleksi (${game.collectedCount}/${game.maxCollection}) bertambah! Tukar XP menjadi voucher di Keranjang Games.'
                                : 'Ketuk tombol di bawah untuk menangkap ${target.name} dan dapatkan +${target.xp} XP!',
                            style: AppTypography.bodySm,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!_caught)
                          LikaButton(
                            label: 'Lempar Keranjang Tangkap!',
                            variant: LikaButtonVariant.primarySolid,
                            isPill: true,
                            onPressed: _catch,
                          )
                        else ...[
                          LikaButton(
                            label: 'Lihat Keranjang Games',
                            variant: LikaButtonVariant.primarySolid,
                            isPill: true,
                            onPressed: () => context.pushReplacement(
                              RoutePaths.gamesBasket,
                            ),
                          ),
                          const SizedBox(height: 10),
                          LikaButton(
                            label: 'Cari Apelmon Berikutnya',
                            variant: LikaButtonVariant.outline,
                            isPill: true,
                            onPressed: _nextWild,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Game collection & voucher rewards basket.
class GameBasketScreen extends ConsumerWidget {
  const GameBasketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gamesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Games')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LikaCard(
                  color: AppColors.tileGreenBg,
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.trophy,
                        size: 32,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'LVL ${game.level} • ${game.xp} XP Tersedia',
                              style: AppTypography.headingSm.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              'Koleksi Apelmon: ${game.collectedCount}/${game.maxCollection}',
                              style: AppTypography.bodySm,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text('Hadiah & Koleksi Kamu', style: AppTypography.headingMd),
                const SizedBox(height: 10),
                ...game.discoveredItems.map((item) {
                  final redeemed = game.redeemedIds.contains(item.id);
                  final canAfford = game.xp >= item.xpCost;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LikaCard(
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.tileGreenBg,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Center(
                              child: LikaLogo(
                                variant: LikaLogoVariant.symbol,
                                height: 34,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name, style: AppTypography.headingSm),
                                Text(
                                  '${item.rarity} • Biaya Tukar: ${item.xpCost} XP',
                                  style: AppTypography.caption,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.voucherLabel,
                                  style: AppTypography.label.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          LikaButton(
                            label: redeemed ? 'Ditukar' : 'Tukar',
                            variant: redeemed
                                ? LikaButtonVariant.success
                                : (canAfford
                                    ? LikaButtonVariant.primarySolid
                                    : LikaButtonVariant.outline),
                            size: LikaButtonSize.compact,
                            isFullWidth: false,
                            onPressed: redeemed
                                ? null
                                : () async {
                                    final res = await ref
                                        .read(gamesProvider.notifier)
                                        .redeemReward(item.id);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(res.message)),
                                    );
                                  },
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
