import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/games_provider.dart';

/// Games hub screen matching Figma node 4:2540 ("Games").
class GamesHomeScreen extends ConsumerWidget {
  const GamesHomeScreen({super.key});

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
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundImage:
                                  const AssetImage(AppAssets.gameProfil),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'LVL ${game.level} • ${game.xp} XP',
                                  style: AppTypography.label.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 13.5,
                                  ),
                                ),
                                Text(
                                  game.regionName,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.inkPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => context.push(RoutePaths.gamesArena),
                        icon: const Icon(
                          Icons.settings_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Koleksi Apel Progress Card
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(24),
                    ),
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
                        Text(
                          'PETA PETUALANGAN LIKA',
                          style: AppTypography.caption.copyWith(
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w700,
                            color: AppColors.inkPrimary,
                          ),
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
                    child: FloatingActionButton.small(
                      heroTag: 'games_trophy',
                      backgroundColor: AppColors.primaryBright,
                      foregroundColor: Colors.white,
                      onPressed: () => context.push(RoutePaths.gamesBasket),
                      child: const Icon(LucideIcons.trophy),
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
                          width: 82,
                          height: 82,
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
                const SizedBox(height: 20),

                // Penemuan Terdekat Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            color: AppColors.tileGreenBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.radar_rounded,
                            color: AppColors.primary,
                            size: 28,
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
                                'Jalan 50m untuk mengungkap rahasia',
                                style: AppTypography.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Primary Catch CTA
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: LikaButton(
                    label: 'TANGKAP APELMON',
                    icon: Icons.gps_fixed_rounded,
                    borderRadius: 999,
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

/// Maps Game Arena matching Figma node 4:2803.
class GameArenaScreen extends StatelessWidget {
  const GameArenaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maps Game Arena')),
      body: FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(-7.8614, 112.5292),
          initialZoom: 14.2,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.lika.mobile',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: const LatLng(-7.8614, 112.5292),
                width: 48,
                height: 48,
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
                width: 48,
                height: 48,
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
  bool _caught = false;

  Future<void> _catch() async {
    await ref.read(gamesProvider.notifier).catchApelmon(
          name: 'Apelmon Emas Manalagi',
          xpGain: 50,
        );
    if (!mounted) return;
    setState(() => _caught = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tangkap Apelmon')),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const StatusBadge(
                  label: 'APELMON LANGKA MUNCUL!',
                  backgroundColor: Colors.white,
                  textColor: AppColors.primary,
                ),
                const Spacer(),
                AnimatedScale(
                  scale: _caught ? 0.85 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.asset(
                      AppAssets.gameMaskot,
                      width: 210,
                      height: 210,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  _caught
                      ? 'Berhasil Ditangkap! +50 XP'
                      : 'Apelmon Emas Manalagi',
                  style: AppTypography.headingLg.copyWith(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  _caught
                      ? 'Koleksi Apelmon kamu bertambah! Cek Keranjang Games untuk menukar hadiah.'
                      : 'Ketuk tombol di bawah untuk menangkap Apelmon sebelum melompat ke pohon lain!',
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
                    label: 'Tangkap Lagi',
                    variant: LikaButtonVariant.outline,
                    onPressed: () => setState(() => _caught = false),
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
                        'LVL ${game.level} • ${game.xp} XP',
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
                            '${item.rarity} • +${item.xpValue} XP',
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
                    ElevatedButton(
                      onPressed: redeemed
                          ? null
                          : () {
                              ref
                                  .read(gamesProvider.notifier)
                                  .redeemReward(item.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${item.voucherLabel} berhasil ditukar!',
                                  ),
                                ),
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(redeemed ? 'Ditukar' : 'Tukar'),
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
