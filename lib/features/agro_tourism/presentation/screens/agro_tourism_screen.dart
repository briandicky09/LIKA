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
import '../../../../core/widgets/lika_image.dart';
import '../../../../core/widgets/offline_aware_map.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/agro_tourism_provider.dart';

/// Mobile-first Agro Tourism catalog with AppBar, sticky filters,
/// responsive 16:9 orchard cards, map preview, and promo entry.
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
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        centerTitle: false,
        title: const Text('Jelajah Agrowisata'),
        actions: [
          LikaIconButton(
            icon: LucideIcons.ticketPercent,
            tooltip: 'Paket Promo',
            onPressed: () => context.push(RoutePaths.agroPromo),
          ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: LikaIconButton(
              icon: LucideIcons.map,
              tooltip: 'Peta Agrowisata',
              onPressed: () => context.push(RoutePaths.agroMap),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Search Field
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
                      borderRadius: AppRadii.pillRadius,
                      borderSide:
                          const BorderSide(color: AppColors.borderSubtle),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadii.pillRadius,
                      borderSide:
                          const BorderSide(color: AppColors.borderSubtle),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Category Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final selected = state.selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          labelStyle: AppTypography.label.copyWith(
                            color:
                                selected ? Colors.white : AppColors.inkPrimary,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadii.pillRadius,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.borderSubtle,
                            ),
                          ),
                          onSelected: (_) => ref
                              .read(agroTourismProvider.notifier)
                              .setCategory(cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),

                // Compact Map Banner
                LikaCard(
                  padding: EdgeInsets.zero,
                  onTap: () => context.push(RoutePaths.agroMap),
                  child: SizedBox(
                    height: 98,
                    child: ClipRRect(
                      borderRadius: AppRadii.cardRadius,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(AppAssets.agroMapPreview,
                              fit: BoxFit.cover),
                          Container(
                            color: Colors.black.withValues(alpha: 0.2),
                          ),
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: AppRadii.pillRadius,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    LucideIcons.map,
                                    size: 16,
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
                const SizedBox(height: 14),

                // Promo Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                    ),
                    borderRadius: AppRadii.cardRadius,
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
                            const SizedBox(height: 4),
                            Text(
                              'Klaim voucher lokal untuk kunjungan akhir pekan.',
                              style: AppTypography.bodySm.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            const SizedBox(height: 12),
                            LikaButton(
                              label: 'KLAIM PROMO',
                              variant: LikaButtonVariant.cream,
                              size: LikaButtonSize.compact,
                              isFullWidth: false,
                              isPill: true,
                              onPressed: () =>
                                  context.push(RoutePaths.agroPromo),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(
                        LucideIcons.ticketPercent,
                        size: 48,
                        color: Colors.white.withValues(alpha: 0.28),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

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
                        ref
                            .read(agroTourismProvider.notifier)
                            .setCategory('Semua');
                        ref
                            .read(agroTourismProvider.notifier)
                            .setSearchQuery('');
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
                        ref
                            .read(agroTourismProvider.notifier)
                            .setCategory('Semua');
                        ref
                            .read(agroTourismProvider.notifier)
                            .setSearchQuery('');
                      },
                    ),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isTablet =
                          AppBreakpoints.isTablet(constraints.maxWidth);
                      if (!isTablet) {
                        return Column(
                          children: items
                              .map(
                                (dest) => Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: _DestinationCard(
                                    destination: dest,
                                    isFav: state.favoriteIds.contains(dest.id),
                                    onFavToggle: () => ref
                                        .read(agroTourismProvider.notifier)
                                        .toggleFavorite(dest.id),
                                    onTap: () => context.push(
                                      RoutePaths.agroDetailPath(dest.id),
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      }
                      final cardW = (constraints.maxWidth - 14) / 2;
                      return Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: items
                            .map(
                              (dest) => SizedBox(
                                width: cardW,
                                child: _DestinationCard(
                                  destination: dest,
                                  isFav: state.favoriteIds.contains(dest.id),
                                  onFavToggle: () => ref
                                      .read(agroTourismProvider.notifier)
                                      .toggleFavorite(dest.id),
                                  onTap: () => context.push(
                                    RoutePaths.agroDetailPath(dest.id),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                const SizedBox(height: 6),

                // Digro Tips Card
                LikaCard(
                  color: AppColors.surfaceMuted,
                  padding: const EdgeInsets.all(14),
                  onTap: () => context.push(RoutePaths.agroAi),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const LikaAssetImage(
                        asset: AppAssets.agroAiAvatar,
                        width: 52,
                        height: 52,
                        borderRadius: 14,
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
                              '"Disarankan berkunjung ke kebun apel sebelum jam 10 pagi agar buah tetap segar dan udara sejuk."',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Wrap(
                              spacing: 8,
                              runSpacing: 6,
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
        ],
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
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(
                    destination.imageAsset,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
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
                          Text(
                            destination.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.headingSm,
                          ),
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
                const SizedBox(height: 12),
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

/// Interactive OfflineAwareMap for Batu agro destinations.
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
            bottom: 20,
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppBreakpoints.maxContentWidth,
                  ),
                  child: LikaCard(
                    padding: const EdgeInsets.all(14),
                    onTap: () =>
                        context.push(RoutePaths.agroDetailPath(selected.id)),
                    child: Row(
                      children: [
                        LikaAssetImage(
                          asset: selected.imageAsset,
                          width: 72,
                          height: 72,
                          borderRadius: 14,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selected.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.headingSm,
                              ),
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Claimable promo vouchers screen.
class PromoPackagesScreen extends ConsumerWidget {
  const PromoPackagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final promos = ref.watch(agroTourismProvider).promos;
    return Scaffold(
      appBar: AppBar(title: const Text('Paket Promo & Voucher')),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: promos.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final promo = promos[index];
          return ResponsiveContent(
            child: LikaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusBadge(
                        label: 'HEMAT ${promo.discountPercent}%',
                        backgroundColor: AppColors.tileGreenBg,
                        textColor: AppColors.primary,
                      ),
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
                    label: promo.claimed
                        ? 'Voucher Sudah Diklaim'
                        : 'Klaim Voucher',
                    variant: promo.claimed
                        ? LikaButtonVariant.success
                        : LikaButtonVariant.primarySolid,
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
            ),
          );
        },
      ),
    );
  }
}
