import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/lika_image.dart';
import '../../../../core/widgets/lika_logo.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../agro_tourism/presentation/providers/agro_tourism_provider.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';
import '../../../market/presentation/providers/market_provider.dart';
import '../../../orders/presentation/providers/orders_provider.dart';

/// Mobile-first Beranda screen with docked AppBar, responsive bento tiles,
/// orchard recommendations, Digro AI shortcut, and interactive moment previews.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final PageController _bannerCtrl = PageController();
  final TextEditingController _searchCtrl = TextEditingController();
  int _bannerIndex = 0;
  String _searchText = '';

  @override
  void dispose() {
    _bannerCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openProfileSheet() {
    final auth = ref.read(authSessionProvider);
    final user = auth.user;
    AppBottomSheet.show<void>(
      context,
      title: user?.name ?? 'Sobat Agro LIKA',
      subtitle: user?.email ?? 'sobat.agro@lika.id',
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LikaCard(
            color: AppColors.tileGreenBg,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(LucideIcons.wifiOff, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Aplikasi berjalan dalam Mode Offline Lokal di Kota Batu. Semua pesanan, keranjang & poin tersimpan aman di perangkat.',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          LikaButton(
            label: 'Buka Dashboard Bisnis & Akun',
            variant: LikaButtonVariant.primarySolid,
            icon: LucideIcons.store,
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go(RoutePaths.bisnis);
            },
          ),
          const SizedBox(height: 10),
          LikaButton(
            label: 'Lihat Semua Pesanan',
            variant: LikaButtonVariant.outline,
            icon: LucideIcons.receiptText,
            onPressed: () {
              Navigator.of(ctx).pop();
              context.go(RoutePaths.pesanan);
            },
          ),
        ],
      ),
    );
  }

  void _openMomentDetail(TourismMoment moment) {
    AppBottomSheet.show<void>(
      context,
      title: moment.title,
      subtitle: 'Dibagikan oleh ${moment.username}',
      builder: (ctx) => Consumer(
        builder: (ctx, sheetRef, _) {
          final current = sheetRef
              .watch(agroTourismProvider)
              .moments
              .firstWhere((m) => m.id == moment.id, orElse: () => moment);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LikaAssetImage(
                asset: current.imageAsset,
                aspectRatio: 16 / 10,
                borderRadius: 18,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundImage: AssetImage(current.avatarAsset),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(current.username, style: AppTypography.label),
                        Text(
                          '${current.likes} suka • ${current.viewsLabel} tayangan',
                          style: AppTypography.caption,
                        ),
                      ],
                    ),
                  ),
                  LikaIconButton(
                    icon: current.isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    iconColor: current.isLiked
                        ? AppColors.accentOrange
                        : AppColors.inkSecondary,
                    style: LikaIconButtonStyle.tinted,
                    tooltip: 'Sukai momen',
                    onPressed: () => sheetRef
                        .read(agroTourismProvider.notifier)
                        .toggleMomentLike(current.id),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LikaButton(
                label: 'Kunjungi Kebun Wisata',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.push(RoutePaths.agroDetailPath(current.destinationId));
                },
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final agroState = ref.watch(agroTourismProvider);
    final market = ref.watch(marketProvider);
    final auth = ref.watch(authSessionProvider);
    final orders = ref.watch(ordersProvider);

    final activeOrders =
        orders.where((o) => o.status != OrderStatus.completed).toList();
    final highlightOrder = activeOrders.isNotEmpty
        ? activeOrders.first
        : (orders.isNotEmpty ? orders.first : null);

    final q = _searchText.trim().toLowerCase();
    final matchedDestinations = q.isEmpty
        ? const <AgroDestination>[]
        : agroState.destinations
            .where(
              (d) =>
                  d.name.toLowerCase().contains(q) ||
                  d.location.toLowerCase().contains(q) ||
                  d.activityTag.toLowerCase().contains(q),
            )
            .toList();
    final matchedProducts = q.isEmpty
        ? const <MarketProduct>[]
        : market.products
            .where(
              (p) =>
                  p.name.toLowerCase().contains(q) ||
                  p.tasteNotes.toLowerCase().contains(q),
            )
            .toList();
    final filteredMoments = q.isEmpty
        ? agroState.moments
        : agroState.moments
            .where(
              (m) =>
                  m.title.toLowerCase().contains(q) ||
                  m.username.toLowerCase().contains(q),
            )
            .toList();

    final animDuration = AppMotion.durationOrZero(context, AppMotion.fast);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        centerTitle: false,
        titleSpacing: 16,
        title: const LikaLogo(
          variant: LikaLogoVariant.horizontal,
          height: 30,
        ),
        actions: [
          LikaIconButton(
            icon: LucideIcons.shoppingCart,
            tooltip: 'Keranjang Pasar Rakyat',
            badgeCount: market.totalItems,
            onPressed: () => context.push(RoutePaths.marketCart),
          ),
          const SizedBox(width: 6),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: _openProfileSheet,
              borderRadius: AppRadii.pillRadius,
              child: CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary,
                child: Text(
                  (auth.user?.name.isNotEmpty ?? false)
                      ? auth.user!.name[0].toUpperCase()
                      : 'S',
                  style: AppTypography.label.copyWith(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ),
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
                // Greeting & Offline Status Pill
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Halo, ${auth.user?.name ?? 'Sobat Agro'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.headingMd,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Temukan kebun & panen segar Desa Bumiaji',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const StatusBadge(
                      label: 'Offline Ready',
                      icon: Icons.check_circle_outline_rounded,
                      backgroundColor: AppColors.tileGreenBg,
                      textColor: AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Search Field
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _searchText = v),
                  onSubmitted: (v) {
                    if (v.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Masukkan kata kunci buah atau wisata.'),
                        ),
                      );
                      return;
                    }
                    ref.read(agroTourismProvider.notifier).setSearchQuery(v);
                    context.go(RoutePaths.jelajah);
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari buah segar atau paket wisata...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.inkSecondary,
                    ),
                    suffixIcon: _searchText.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(Icons.close_rounded, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchText = '');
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

                // Live Local Search Results
                if (q.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    'Hasil Pencarian ("${_searchText.trim()}")',
                    style: AppTypography.headingSm,
                  ),
                  const SizedBox(height: 8),
                  if (matchedDestinations.isEmpty &&
                      matchedProducts.isEmpty &&
                      filteredMoments.isEmpty)
                    AppEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Tidak Ada Hasil',
                      subtitle:
                          'Coba kata kunci seperti "Apel", "Batu", "Sayur", atau "Stroberi".',
                      action: LikaButton(
                        label: 'Reset Pencarian',
                        isFullWidth: false,
                        size: LikaButtonSize.compact,
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchText = '');
                        },
                      ),
                    )
                  else ...[
                    ...matchedDestinations.map(
                      (d) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: LikaCard(
                          padding: const EdgeInsets.all(12),
                          onTap: () =>
                              context.push(RoutePaths.agroDetailPath(d.id)),
                          child: Row(
                            children: [
                              LikaAssetImage(
                                asset: d.imageAsset,
                                width: 48,
                                height: 48,
                                borderRadius: 10,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(d.name, style: AppTypography.label),
                                    Text(
                                      'Agro Tourism • ${CurrencyFormatter.formatRp(d.price)}',
                                      style: AppTypography.caption,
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
                    ...matchedProducts.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: LikaCard(
                          padding: const EdgeInsets.all(12),
                          onTap: () =>
                              context.push(RoutePaths.productDetailPath(p.id)),
                          child: Row(
                            children: [
                              LikaAssetImage(
                                asset: p.imageAsset,
                                width: 48,
                                height: 48,
                                borderRadius: 10,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.name, style: AppTypography.label),
                                    Text(
                                      'Pasar Rakyat • ${CurrencyFormatter.formatIdr(p.price)}',
                                      style: AppTypography.caption,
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
                  ],
                ],
                const SizedBox(height: 16),

                // Proportional Promo Banner Carousel
                AspectRatio(
                  aspectRatio: 16 / 8.2,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      children: [
                        PageView.builder(
                          controller: _bannerCtrl,
                          itemCount: agroState.promos.length,
                          onPageChanged: (i) =>
                              setState(() => _bannerIndex = i),
                          itemBuilder: (context, idx) {
                            final promo = agroState.promos[idx];
                            return GestureDetector(
                              onTap: () => context.push(RoutePaths.agroPromo),
                              child: DecoratedBox(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Color(0xFF1B5E20),
                                      Color(0xFF2E7D32),
                                    ],
                                  ),
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Opacity(
                                      opacity: 0.28,
                                      child: Image.asset(
                                        AppAssets.kebunCakka,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(18),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withValues(alpha: 0.2),
                                              borderRadius: AppRadii.pillRadius,
                                            ),
                                            child: Text(
                                              'PROMO TERBATAS',
                                              style:
                                                  AppTypography.caption.copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            promo.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.headingMd
                                                .copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w800,
                                              height: 1.2,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            promo.subtitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.bodySm.copyWith(
                                              color: Colors.white
                                                  .withValues(alpha: 0.9),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        Positioned(
                          right: 14,
                          bottom: 12,
                          child: Row(
                            children:
                                List.generate(agroState.promos.length, (i) {
                              final active = i == _bannerIndex;
                              return GestureDetector(
                                onTap: () => _bannerCtrl.animateToPage(
                                  i,
                                  duration: animDuration,
                                  curve: AppMotion.easeOut,
                                ),
                                child: AnimatedContainer(
                                  duration: animDuration,
                                  margin: const EdgeInsets.only(left: 5),
                                  height: 6,
                                  width: active ? 18 : 6,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? Colors.white
                                        : Colors.white.withValues(alpha: 0.45),
                                    borderRadius: AppRadii.pillRadius,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Adaptive 6 Quick Access Tiles (3 cols phone, 6 cols tablet)
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols =
                        AppBreakpoints.isTablet(constraints.maxWidth) ? 6 : 3;
                    final tileWidth =
                        (constraints.maxWidth - (cols - 1) * 10) / cols;
                    final tiles = [
                      _QuickTileData(
                        label: 'Agro Tourism',
                        bgColor: AppColors.tileGreenBg,
                        icon: const Icon(
                          LucideIcons.leaf,
                          color: AppColors.primary,
                          size: 24,
                        ),
                        onTap: () => context.push(RoutePaths.agroTourismPage),
                      ),
                      _QuickTileData(
                        label: 'Pasar',
                        bgColor: AppColors.tileOrangeBg,
                        icon: const Icon(
                          LucideIcons.shoppingBasket,
                          color: AppColors.accentOrange,
                          size: 24,
                        ),
                        onTap: () => context.push(RoutePaths.pasarPage),
                      ),
                      _QuickTileData(
                        label: 'Game',
                        bgColor: AppColors.tileGameBg,
                        icon: const Icon(
                          LucideIcons.gamepad2,
                          color: Color(0xFF2E7D32),
                          size: 24,
                        ),
                        onTap: () => context.push(RoutePaths.games),
                      ),
                      _QuickTileData(
                        label: 'UMKM Kita',
                        bgColor: AppColors.tileMintBg,
                        icon: const Icon(
                          LucideIcons.store,
                          color: Color(0xFF047857),
                          size: 24,
                        ),
                        onTap: () => context.push(RoutePaths.umkmPage),
                      ),
                      _QuickTileData(
                        label: 'Donasi',
                        bgColor: AppColors.tilePinkBg,
                        icon: const Icon(
                          LucideIcons.handHeart,
                          color: Color(0xFFDB2777),
                          size: 24,
                        ),
                        onTap: () => context.push(RoutePaths.donasi),
                      ),
                      _QuickTileData(
                        label: 'Agro AI',
                        bgColor: AppColors.tileSkyBg,
                        icon: const LikaAssetImage(
                          asset: AppAssets.agroAiAvatar,
                          width: 38,
                          height: 38,
                          borderRadius: 12,
                        ),
                        onTap: () => context.push(RoutePaths.agroAi),
                      ),
                    ];
                    return Wrap(
                      spacing: 10,
                      runSpacing: 12,
                      children: tiles
                          .map(
                            (t) => SizedBox(
                              width: tileWidth,
                              child: _QuickTile(data: t),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
                const SizedBox(height: 18),

                // Active / Recent Order Card
                if (highlightOrder != null) ...[
                  LikaCard(
                    padding: const EdgeInsets.all(14),
                    color: AppColors.surface,
                    onTap: () => context.push(
                      RoutePaths.orderTrackingPath(highlightOrder.resiCode),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: AppColors.tileGreenBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            LucideIcons.truck,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activeOrders.isNotEmpty
                                    ? 'PESANAN AKTIF'
                                    : 'PESANAN TERAKHIR',
                                style: AppTypography.caption.copyWith(
                                  fontSize: 10,
                                  letterSpacing: 0.6,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                highlightOrder.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.label.copyWith(
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                highlightOrder.driverStatus,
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
                        const SizedBox(width: 8),
                        LikaButton(
                          label: 'LACAK',
                          variant: LikaButtonVariant.primarySolid,
                          size: LikaButtonSize.compact,
                          isFullWidth: false,
                          isPill: true,
                          onPressed: () => context.push(
                            RoutePaths.orderTrackingPath(
                              highlightOrder.resiCode,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Rekomendasi Kebun Preview Strip
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Rekomendasi Kebun',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headingMd,
                      ),
                    ),
                    LikaButton(
                      label: 'Jelajahi',
                      variant: LikaButtonVariant.text,
                      size: LikaButtonSize.compact,
                      isFullWidth: false,
                      onPressed: () => context.go(RoutePaths.jelajah),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 186,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: agroState.destinations.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final dest = agroState.destinations[index];
                      return SizedBox(
                        width: 220,
                        child: LikaCard(
                          padding: EdgeInsets.zero,
                          onTap: () => context.push(
                            RoutePaths.agroDetailPath(dest.id),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LikaAssetImage(
                                asset: dest.imageAsset,
                                height: 102,
                                width: double.infinity,
                                borderRadius: 16,
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      dest.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.label.copyWith(
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star_rounded,
                                          size: 14,
                                          color: AppColors.accentAmber,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          '${dest.rating}',
                                          style: AppTypography.caption.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          CurrencyFormatter.formatRp(dest.price),
                                          style: AppTypography.label.copyWith(
                                            color: AppColors.primary,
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
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),

                // Digro AI Banner Shortcut
                LikaCard(
                  color: AppColors.tileGreenBg,
                  padding: const EdgeInsets.all(14),
                  onTap: () => context.push(RoutePaths.agroAi),
                  child: Row(
                    children: [
                      const LikaAssetImage(
                        asset: AppAssets.agroAiAvatar,
                        width: 48,
                        height: 48,
                        borderRadius: 14,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tanya Digro AI (Offline)',
                              style: AppTypography.headingSm.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Butuh rekomendasi jam petik apel atau oleh-oleh Batu?',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.inkPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Momen Wisata Section Header
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Momen Wisata',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.headingMd,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const StatusBadge(
                            label: 'BARU',
                            backgroundColor: AppColors.accentOrange,
                            textColor: Colors.white,
                          ),
                        ],
                      ),
                    ),
                    LikaButton(
                      label: 'Lihat Semua',
                      variant: LikaButtonVariant.text,
                      size: LikaButtonSize.compact,
                      isFullWidth: false,
                      onPressed: () => context.go(RoutePaths.jelajah),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Momen Wisata Horizontal Story Cards
                SizedBox(
                  height: 224,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: filteredMoments.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final moment = filteredMoments[index];
                      return _MomentCard(
                        moment: moment,
                        onLike: () => ref
                            .read(agroTourismProvider.notifier)
                            .toggleMomentLike(moment.id),
                        onTap: () => _openMomentDetail(moment),
                      );
                    },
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

class _QuickTileData {
  const _QuickTileData({
    required this.label,
    required this.bgColor,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Color bgColor;
  final Widget icon;
  final VoidCallback onTap;
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({required this.data});

  final _QuickTileData data;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: data.onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: data.bgColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(child: data.icon),
            ),
            const SizedBox(height: 6),
            Text(
              data.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: AppColors.inkPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MomentCard extends StatelessWidget {
  const _MomentCard({
    required this.moment,
    required this.onLike,
    required this.onTap,
  });

  final TourismMoment moment;
  final VoidCallback onLike;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 160,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(moment.imageAsset, fit: BoxFit.cover),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.25),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.74),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 10,
                top: 10,
                right: 10,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundImage: AssetImage(moment.avatarAsset),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        moment.username,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      moment.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.label.copyWith(
                        color: Colors.white,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: onLike,
                          child: Row(
                            children: [
                              AnimatedScale(
                                scale: moment.isLiked ? 1.15 : 1.0,
                                duration: AppMotion.durationOrZero(
                                  context,
                                  AppMotion.fast,
                                ),
                                child: Icon(
                                  moment.isLiked
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 16,
                                  color: moment.isLiked
                                      ? AppColors.accentOrange
                                      : Colors.white,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${moment.likes}',
                                style: AppTypography.caption.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.visibility_outlined,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            moment.viewsLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption.copyWith(
                              color: Colors.white,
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
    );
  }
}
