import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import '../../../../core/widgets/status_badge.dart';
import '../../../agro_tourism/presentation/providers/agro_tourism_provider.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';
import '../../../market/presentation/providers/market_provider.dart';
import '../../../orders/presentation/providers/orders_provider.dart';

/// Home screen matching Figma node 4:1201 ("Beranda") with complete local search,
/// account header, live cart badge, and interactive moment previews.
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

  void _openMomentDetail(TourismMoment moment) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, sheetRef, _) {
          final current = sheetRef
              .watch(agroTourismProvider)
              .moments
              .firstWhere((m) => m.id == moment.id, orElse: () => moment);
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    current.imageAsset,
                    height: 220,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: AssetImage(current.avatarAsset),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        current.username,
                        style: AppTypography.label,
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
                const SizedBox(height: 8),
                Text(current.title, style: AppTypography.headingMd),
                const SizedBox(height: 4),
                Text(
                  '${current.likes} suka • ${current.viewsLabel} tayangan',
                  style: AppTypography.caption,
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
            ),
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
    final highlightOrder =
        activeOrders.isNotEmpty ? activeOrders.first : (orders.isNotEmpty ? orders.first : null);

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

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 108),
          children: [
            // Greeting & Quick Profile/Cart Header
            Row(
              children: [
                GestureDetector(
                  onTap: () => context.go(RoutePaths.bisnis),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      (auth.user?.name.isNotEmpty ?? false)
                          ? auth.user!.name[0].toUpperCase()
                          : 'S',
                      style: AppTypography.label.copyWith(
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Halo, ${auth.user?.name ?? 'Sobat Agro'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.headingSm,
                      ),
                      const SizedBox(height: 2),
                      const StatusBadge(
                        label: 'Mode Offline Siap • Kota Batu',
                        backgroundColor: AppColors.tileGreenBg,
                        textColor: AppColors.primary,
                      ),
                    ],
                  ),
                ),
                LikaIconButton(
                  icon: LucideIcons.shoppingCart,
                  tooltip: 'Keranjang Pasar Rakyat',
                  badgeCount: market.totalItems,
                  onPressed: () => context.push(RoutePaths.marketCart),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Search Bar Pill with Clear Action
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFECEFED),
                borderRadius: BorderRadius.circular(28),
              ),
              child: TextField(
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
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),

            // Live Local Search Results when query is active
            if (q.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                'Hasil Pencarian Lokal ("${_searchText.trim()}")',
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
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              d.imageAsset,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            ),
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
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              p.imageAsset,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                            ),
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

            // Promo Banner Carousel
            SizedBox(
              height: 168,
              child: ClipRRect(
                borderRadius: AppRadii.bannerRadius,
                child: Stack(
                  children: [
                    PageView.builder(
                      controller: _bannerCtrl,
                      itemCount: agroState.promos.length,
                      onPageChanged: (i) => setState(() => _bannerIndex = i),
                      itemBuilder: (context, idx) {
                        final promo = agroState.promos[idx];
                        return GestureDetector(
                          onTap: () => context.push(RoutePaths.agroPromo),
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: AppColors.bannerGradient,
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Opacity(
                                  opacity: 0.35,
                                  child: Image.asset(
                                    AppAssets.promoBanner,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.22),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Text(
                                          'PROMO TERBATAS',
                                          style: AppTypography.caption.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 10,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        promo.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.headingLg.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          height: 1.15,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        promo.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.bodySm.copyWith(
                                          color: Colors.white
                                              .withValues(alpha: 0.92),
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
                      right: 18,
                      bottom: 12,
                      child: Row(
                        children: List.generate(agroState.promos.length, (i) {
                          final active = i == _bannerIndex;
                          return GestureDetector(
                            onTap: () => _bannerCtrl.animateToPage(
                              i,
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOut,
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.only(left: 5),
                              height: 6,
                              width: active ? 16 : 6,
                              decoration: BoxDecoration(
                                color: active
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(999),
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
            const SizedBox(height: 20),

            // 3x2 Quick Access Tiles (Bento Style)
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
              children: [
                _QuickTile(
                  label: 'Agro Tourism',
                  bgColor: AppColors.tileGreenBg,
                  icon: const Icon(
                    LucideIcons.leaf,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  onTap: () => context.go(RoutePaths.jelajah),
                ),
                _QuickTile(
                  label: 'Pasar',
                  bgColor: AppColors.tileOrangeBg,
                  icon: const Icon(
                    LucideIcons.shoppingBasket,
                    color: AppColors.accentOrange,
                    size: 24,
                  ),
                  onTap: () => context.go(RoutePaths.pasar),
                ),
                _QuickTile(
                  label: 'Game',
                  bgColor: AppColors.tileGameBg,
                  icon: const Icon(
                    LucideIcons.gamepad2,
                    color: Color(0xFF2E7D32),
                    size: 24,
                  ),
                  onTap: () => context.push(RoutePaths.games),
                ),
                _QuickTile(
                  label: 'UMKM Kita',
                  bgColor: AppColors.tileMintBg,
                  icon: const Icon(
                    LucideIcons.store,
                    color: Color(0xFF047857),
                    size: 24,
                  ),
                  onTap: () => context.go(RoutePaths.bisnis),
                ),
                _QuickTile(
                  label: 'Donasi',
                  bgColor: AppColors.tilePinkBg,
                  icon: const Icon(
                    LucideIcons.handHeart,
                    color: Color(0xFFDB2777),
                    size: 24,
                  ),
                  onTap: () => context.push(RoutePaths.donasi),
                ),
                _QuickTile(
                  label: 'Agro AI',
                  bgColor: AppColors.tileSkyBg,
                  icon: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      AppAssets.agroAiAvatar,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  ),
                  onTap: () => context.push(RoutePaths.agroAi),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Active Order Banner Card (PESANAN AKTIF)
            if (highlightOrder != null)
              LikaCard(
                padding: const EdgeInsets.all(14),
                color: const Color(0xFFF3F6F4),
                onTap: () => context.push(
                  RoutePaths.orderTrackingPath(highlightOrder.resiCode),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            LucideIcons.truck,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: highlightOrder.status ==
                                      OrderStatus.completed
                                  ? AppColors.primaryBright
                                  : AppColors.accentOrange,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                          ),
                        ),
                      ],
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
                            highlightOrder.destinationAddress,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.label.copyWith(fontSize: 13),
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
                        RoutePaths.orderTrackingPath(highlightOrder.resiCode),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 22),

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
              height: 248,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filteredMoments.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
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
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.label,
    required this.bgColor,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Color bgColor;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(child: icon),
          ),
          const SizedBox(height: 7),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: AppColors.inkPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
            ),
          ),
        ],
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
        width: 168,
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
                      Colors.black.withValues(alpha: 0.72),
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
                                duration: const Duration(milliseconds: 160),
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
                        Text(
                          moment.viewsLabel,
                          style: AppTypography.caption.copyWith(
                            color: Colors.white,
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
