import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/offline_aware_map.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/agro_tourism_provider.dart';

/// Agro Tourism catalog matching Figma node 4:1402 ("Page Agro Tourism").
class AgroTourismScreen extends ConsumerStatefulWidget {
  const AgroTourismScreen({super.key});

  @override
  ConsumerState<AgroTourismScreen> createState() => _AgroTourismScreenState();
}

class _AgroTourismScreenState extends ConsumerState<AgroTourismScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  static const List<String> _categories = ['Semua', 'Petik Apel', 'Kebun Sayur'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(agroTourismProvider);
    final items = state.filteredDestinations;

    if (_searchCtrl.text != state.searchQuery) {
      _searchCtrl.text = state.searchQuery;
      _searchCtrl.selection = TextSelection.fromPosition(
        TextPosition(offset: _searchCtrl.text.length),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
          children: [
            // Search Input with clear action
            TextField(
              controller: _searchCtrl,
              onChanged: (v) =>
                  ref.read(agroTourismProvider.notifier).setSearchQuery(v),
              decoration: InputDecoration(
                hintText: 'Cari kebun, aktivitas, atau kota...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: state.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref
                              .read(agroTourismProvider.notifier)
                              .setSearchQuery('');
                        },
                      ),
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: AppColors.borderSubtle),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: AppColors.borderSubtle),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Category Filter Chips
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final selected = state.selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: AppColors.primary,
                    backgroundColor: const Color(0xFFE9ECEA),
                    labelStyle: AppTypography.label.copyWith(
                      color: selected ? Colors.white : AppColors.inkPrimary,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                      side: BorderSide.none,
                    ),
                    onSelected: (_) => ref
                        .read(agroTourismProvider.notifier)
                        .setCategory(cat),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Map Preview Banner ("Lihat Sekitar Kamu")
            GestureDetector(
              onTap: () => context.push(RoutePaths.agroMap),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  height: 112,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(AppAssets.agroMapPreview, fit: BoxFit.cover),
                      Container(
                        color: Colors.black.withValues(alpha: 0.14),
                      ),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.12),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                LucideIcons.map,
                                size: 17,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Lihat Sekitar Kamu',
                                style: AppTypography.label,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Family Promo Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: AppColors.bannerGradient,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Paket Wisata Keluarga – Hemat 30%',
                          style: AppTypography.headingMd.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Nikmati akhir pekan seru di kebun pilihan dengan harga spesial.',
                          style: AppTypography.bodySm.copyWith(
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                        const SizedBox(height: 12),
                        LikaButton(
                          label: 'KLAIM PROMO',
                          variant: LikaButtonVariant.cream,
                          size: LikaButtonSize.compact,
                          isFullWidth: false,
                          isPill: true,
                          onPressed: () => context.push(RoutePaths.agroPromo),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    LucideIcons.ticketPercent,
                    size: 56,
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Section Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Wisata Terpopuler',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headingMd,
                  ),
                ),
                LikaButton(
                  label: 'Lihat Semua',
                  variant: LikaButtonVariant.text,
                  size: LikaButtonSize.compact,
                  isFullWidth: false,
                  onPressed: () {
                    _searchCtrl.clear();
                    ref.read(agroTourismProvider.notifier).setCategory('Semua');
                    ref.read(agroTourismProvider.notifier).setSearchQuery('');
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (items.isEmpty)
              AppEmptyState(
                icon: LucideIcons.trees,
                title: 'Kebun Tidak Ditemukan',
                subtitle:
                    'Coba ubah kata kunci pencarian atau pilih kategori Semua.',
                action: LikaButton(
                  label: 'Reset Filter',
                  isFullWidth: false,
                  onPressed: () {
                    _searchCtrl.clear();
                    ref.read(agroTourismProvider.notifier).setCategory('Semua');
                    ref.read(agroTourismProvider.notifier).setSearchQuery('');
                  },
                ),
              )
            else
              ...items.map(
                (dest) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _DestinationCard(
                    destination: dest,
                    isFav: state.favoriteIds.contains(dest.id),
                    onFavToggle: () => ref
                        .read(agroTourismProvider.notifier)
                        .toggleFavorite(dest.id),
                    onTap: () =>
                        context.push(RoutePaths.agroDetailPath(dest.id)),
                  ),
                ),
              ),

            // Digro Tips Card
            LikaCard(
              color: const Color(0xFFEFF3F0),
              padding: const EdgeInsets.all(16),
              onTap: () => context.push(RoutePaths.agroAi),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      AppAssets.agroAiAvatar,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TIPS DARI DIGRO • KETUK UNTUK CHAT',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '"Halo Sahabat LIKA! Disarankan berkunjung ke kebun apel sebelum jam 10 pagi ya, supaya buahnya tetap segar dan udara masih sejuk. Jangan lupa bawa topi!"',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.inkPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Wrap(
                          spacing: 8,
                          children: [
                            StatusBadge(
                              label: '#ProTips',
                              backgroundColor: Colors.white,
                              textColor: AppColors.primary,
                            ),
                            StatusBadge(
                              label: '#MorningFarm',
                              backgroundColor: Colors.white,
                              textColor: AppColors.primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DestinationCard extends StatelessWidget {
  const _DestinationCard({
    required this.destination,
    required this.isFav,
    required this.onFavToggle,
    required this.onTap,
  });

  final AgroDestination destination;
  final bool isFav;
  final VoidCallback onFavToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LikaCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadii.lg),
                ),
                child: Image.asset(
                  destination.imageAsset,
                  height: 175,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                left: 12,
                top: 12,
                child: StatusBadge(
                  label: destination.badgeLabel,
                  icon: destination.isOrganicBadge
                      ? Icons.verified_rounded
                      : Icons.trending_up_rounded,
                  backgroundColor: destination.isOrganicBadge
                      ? Colors.white.withValues(alpha: 0.92)
                      : AppColors.primary,
                  textColor: destination.isOrganicBadge
                      ? AppColors.primary
                      : Colors.white,
                ),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: LikaIconButton(
                  icon: isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  iconColor: isFav ? AppColors.accentOrange : Colors.white,
                  style: LikaIconButtonStyle.translucent,
                  size: 40,
                  tooltip: isFav ? 'Hapus dari favorit' : 'Simpan ke favorit',
                  onPressed: onFavToggle,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(destination.name, style: AppTypography.headingSm),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: AppColors.accentAmber,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${destination.rating} (${destination.reviewCountLabel})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.inkSecondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'MULAI DARI',
                          style: AppTypography.caption.copyWith(fontSize: 9.5),
                        ),
                        Text(
                          CurrencyFormatter.formatRp(destination.price),
                          style: AppTypography.headingSm.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.inkMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          destination.distanceLabel,
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.eco_outlined,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          destination.activityTag,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                LikaButton(
                  label: 'Pesan Sekarang',
                  isPill: true,
                  size: LikaButtonSize.compact,
                  onPressed: onTap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive OfflineAwareMap matching Figma node 4:1569 ("gmaps umkm apel").
class AgroMapScreen extends ConsumerStatefulWidget {
  const AgroMapScreen({super.key});

  @override
  ConsumerState<AgroMapScreen> createState() => _AgroMapScreenState();
}

class _AgroMapScreenState extends ConsumerState<AgroMapScreen> {
  int _selectedIdx = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = ref.watch(agroTourismProvider).destinations;
    final selected = destinations[_selectedIdx];

    return Scaffold(
      appBar: AppBar(title: const Text('Peta Agrowisata Batu')),
      body: Stack(
        children: [
          OfflineAwareMap(
            initialCenter: LatLng(selected.latitude, selected.longitude),
            initialZoom: 13.0,
            offlineLabel: 'Peta Kebun Offline • Kota Batu',
            markers: List.generate(destinations.length, (i) {
              final d = destinations[i];
              final isCurrent = i == _selectedIdx;
              return Marker(
                point: LatLng(d.latitude, d.longitude),
                width: 48,
                height: 48,
                child: GestureDetector(
                  onTap: () => setState(() => _selectedIdx = i),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? AppColors.primary
                          : AppColors.primaryBright,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: const Icon(
                      LucideIcons.trees,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              );
            }),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: LikaCard(
              padding: const EdgeInsets.all(14),
              onTap: () =>
                  context.push(RoutePaths.agroDetailPath(selected.id)),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      selected.imageAsset,
                      width: 78,
                      height: 78,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(selected.name, style: AppTypography.headingSm),
                        const SizedBox(height: 4),
                        Text(
                          selected.distanceLabel,
                          style: AppTypography.caption,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          CurrencyFormatter.formatRp(selected.price),
                          style: AppTypography.label.copyWith(
                            color: AppColors.primary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Claimable promo vouchers screen matching Figma node 4:1681 ("Paket promo").
class PromoPackagesScreen extends ConsumerWidget {
  const PromoPackagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promos = ref.watch(agroTourismProvider).promos;
    return Scaffold(
      appBar: AppBar(title: const Text('Paket Promo & Voucher')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: promos.length,
        separatorBuilder: (context, index) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final promo = promos[index];
          return LikaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge(
                      label: 'HEMAT ${promo.discountPercent}%',
                      backgroundColor: AppColors.tileGreenBg,
                      textColor: AppColors.primary,
                    ),
                    const Spacer(),
                    Text(
                      'Kode: ${promo.code}',
                      style: AppTypography.label.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(promo.title, style: AppTypography.headingSm),
                const SizedBox(height: 4),
                Text(promo.subtitle, style: AppTypography.bodySm),
                const SizedBox(height: 14),
                LikaButton(
                  label: promo.claimed ? 'Voucher Sudah Diklaim' : 'Klaim Voucher',
                  variant: promo.claimed
                      ? LikaButtonVariant.success
                      : LikaButtonVariant.primaryGradient,
                  size: LikaButtonSize.compact,
                  onPressed: promo.claimed
                      ? null
                      : () async {
                          final ok = await ref
                              .read(agroTourismProvider.notifier)
                              .claimPromo(promo.id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Voucher ${promo.code} berhasil diklaim & tersimpan!'
                                    : 'Voucher ${promo.code} sudah pernah diklaim.',
                              ),
                            ),
                          );
                        },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
