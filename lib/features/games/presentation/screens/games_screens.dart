import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/offline_aware_map.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/games_provider.dart';

/// Games hub screen matching Figma node 4:2540 ("Games").
class GamesHomeScreen extends ConsumerWidget {
  const GamesHomeScreen({super.key});

  void _openSettingsSheet(BuildContext context, WidgetRef ref, GameState game) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Pengaturan Game Petualangan', style: AppTypography.headingMd),
            const SizedBox(height: 8),
            Text(
              'Level ${game.level} (${game.xp} XP) • Koleksi ${game.collectedCount}/${game.maxCollection}. Semua progres tersimpan otomatis secara offline di perangkat.',
              style: AppTypography.bodySm,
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
                final ok = await showDialog<bool>(
                  context: ctx,
                  builder: (dCtx) => AlertDialog(
                    title: const Text('Reset Progres Game?'),
                    content: const Text(
                      'Level, XP, dan voucher game yang sudah ditukar akan dikembalikan ke status awal.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dCtx).pop(false),
                        child: const Text('Batal'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(dCtx).pop(true),
                        child: Text(
                          'Reset',
                          style: TextStyle(color: AppColors.dangerText),
                        ),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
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
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gamesProvider);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(AppAssets.gameOrchardBg, fit: BoxFit.cover),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: 0.92),
                  Colors.black.withValues(alpha: 0.15),
                  Colors.black.withValues(alpha: 0.45),
                ],
                stops: const [0.0, 0.35, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      LikaIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Kembali',
                        iconColor: AppColors.primary,
                        onPressed: () => context.pop(),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircleAvatar(
                              radius: 18,
                              backgroundImage: AssetImage(AppAssets.gameProfil),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'LVL ${game.level} • ${game.xp} XP',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.label.copyWith(
                                      color: AppColors.primary,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  Text(
                                    game.regionName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.caption.copyWith(
                                      color: AppColors.inkPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      LikaIconButton(
                        icon: Icons.settings_rounded,
                        tooltip: 'Pengaturan Game',
                        iconColor: AppColors.primary,
                        onPressed: () =>
                            _openSettingsSheet(context, ref, game),
                      ),
                    ],
                  ),
                ),

                // Koleksi Apel Progress Card (tappable to open Game Arena)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: LikaCard(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: 24,
                    padding: const EdgeInsets.all(16),
                    onTap: () => context.push(RoutePaths.gamesArena),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              LucideIcons.leaf,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Koleksi Apel',
                              style: AppTypography.label.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${game.collectedCount}/${game.maxCollection}',
                              style: AppTypography.label,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: game.progressRatio,
                            minHeight: 9,
                            backgroundColor: AppColors.borderSubtle,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primaryBright,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'PETA PETUALANGAN LIKA',
                              style: AppTypography.caption.copyWith(
                                letterSpacing: 1.0,
                                fontWeight: FontWeight.w700,
                                color: AppColors.inkPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.open_in_new_rounded,
                              size: 12,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Trophy Floating Button
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 20, top: 12),
                    child: LikaFab(
                      icon: LucideIcons.trophy,
                      tooltip: 'Keranjang Hadiah & Voucher',
                      onPressed: () => context.push(RoutePaths.gamesBasket),
                    ),
                  ),
                ),

                const Spacer(),

                // Apelmon Mascot + Speech Bubble
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.asset(
                          AppAssets.gameMaskot,
                          width: 78,
                          height: 78,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.primary),
                          ),
                          child: Text(
                            'Psst! Ada Apel Emas langka dekat Kincir Ria!',
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.inkPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Penemuan Terdekat Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: LikaCard(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: 24,
                    padding: const EdgeInsets.all(16),
                    onTap: () => context.push(RoutePaths.gamesArena),
                    child: Row(
                      children: [
                        Container(
                          width: 52,
                          height: 52,
                          decoration: const BoxDecoration(
                            color: AppColors.tileGreenBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.radar_rounded,
                            color: AppColors.primary,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const StatusBadge(label: 'PENEMUAN TERDEKAT'),
                              const SizedBox(height: 6),
                              Text(
                                '3 Apelmon & 2 Jajanan ditemukan!',
                                style: AppTypography.label.copyWith(
                                  fontSize: 13.5,
                                ),
                              ),
                              Text(
                                'Ketuk untuk buka arena peta Batu',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Primary Catch CTA
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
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

/// Maps Game Arena matching Figma node 4:2803 with OfflineAwareMap.
class GameArenaScreen extends StatelessWidget {
  const GameArenaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maps Game Arena')),
      body: OfflineAwareMap(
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
    );
  }
}

/// Interactive Catch Apelmon mini-game matching Figma node 4:2862.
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

    return Scaffold(
      appBar: AppBar(title: const Text('Tangkap Apelmon')),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                StatusBadge(
                  label:
                      '${target.rarity.toUpperCase()} • LVL ${game.level} (${game.xp} XP)',
                  backgroundColor: Colors.white,
                  textColor: AppColors.primary,
                ),
                const Spacer(),
                AnimatedScale(
                  scale: _caught ? 0.88 : 1.0,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutBack,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset(
                      AppAssets.gameMaskot,
                      width: 200,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  _caught
                      ? 'Berhasil Ditangkap! +${target.xp} XP'
                      : target.name,
                  style: AppTypography.headingLg.copyWith(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _caught
                      ? 'Koleksi (${game.collectedCount}/${game.maxCollection}) bertambah! Tukar XP menjadi voucher di Keranjang Games.'
                      : 'Ketuk tombol di bawah untuk menangkap ${target.name} dan dapatkan +${target.xp} XP!',
                  style: AppTypography.bodySm.copyWith(
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                if (!_caught)
                  LikaButton(
                    label: 'Lempar Keranjang Tangkap!',
                    variant: LikaButtonVariant.cream,
                    onPressed: _catch,
                  )
                else ...[
                  LikaButton(
                    label: 'Lihat Keranjang Games',
                    variant: LikaButtonVariant.cream,
                    onPressed: () => context.pushReplacement(
                      RoutePaths.gamesBasket,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LikaButton(
                    label: 'Cari Apelmon Berikutnya',
                    variant: LikaButtonVariant.outline,
                    onPressed: _nextWild,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Game collection & voucher rewards basket matching Figma node 4:2650.
class GameBasketScreen extends ConsumerWidget {
  const GameBasketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gamesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Games')),
      body: ListView(
        padding: const EdgeInsets.all(16),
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
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        AppAssets.gameMaskot,
                        width: 54,
                        height: 54,
                        fit: BoxFit.cover,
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
    );
  }
}
