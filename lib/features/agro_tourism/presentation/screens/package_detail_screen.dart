import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/lika_image.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';
import '../../../market/presentation/providers/market_provider.dart';
import '../../../orders/presentation/providers/orders_provider.dart';
import '../providers/agro_tourism_provider.dart';

/// Mobile-first Package Detail screen using CustomScrollView + collapsible SliverAppBar,
/// pill tabs, and standardized AppBottomSheet composers.
class PackageDetailScreen extends ConsumerStatefulWidget {
  const PackageDetailScreen({super.key, required this.destinationId});

  final String destinationId;

  @override
  ConsumerState<PackageDetailScreen> createState() =>
      _PackageDetailScreenState();
}

class _PackageDetailScreenState extends ConsumerState<PackageDetailScreen> {
  int _photoIndex = 0;
  int _tabIndex = 0;

  static const List<String> _tabs = [
    'Tentang Paket',
    'Fasilitas',
    'Ulasan',
    'Diskusi',
  ];

  void _openAddReviewSheet(AgroDestination dest) {
    final commentCtrl = TextEditingController();
    int rating = 5;
    AppBottomSheet.show<void>(
      context,
      title: 'Tulis Ulasan Pengunjung',
      subtitle: dest.packageTitle,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: List.generate(5, (i) {
                final star = i + 1;
                return IconButton(
                  onPressed: () => setSheetState(() => rating = star),
                  icon: Icon(
                    Icons.star_rounded,
                    color: star <= rating
                        ? AppColors.accentAmber
                        : AppColors.borderSubtle,
                    size: 30,
                  ),
                );
              }),
            ),
            TextField(
              controller: commentCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Bagikan pengalaman petik buah di kebun ini...',
              ),
            ),
            const SizedBox(height: 16),
            LikaButton(
              label: 'Kirim Ulasan Lokal',
              onPressed: () async {
                if (commentCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tulis komentar ulasan terlebih dahulu.'),
                    ),
                  );
                  return;
                }
                final userName =
                    ref.read(authSessionProvider).user?.name ?? 'Sobat Agro';
                await ref.read(agroTourismProvider.notifier).addReview(
                      dest.id,
                      TourReview(
                        author: userName,
                        timeAgo: 'Baru saja',
                        rating: rating,
                        comment: commentCtrl.text.trim(),
                      ),
                    );
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();
                setState(() => _tabIndex = 2);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openAskQuestionSheet(AgroDestination dest) {
    final qCtrl = TextEditingController();
    AppBottomSheet.show<void>(
      context,
      title: 'Tanya Pengelola Kebun',
      subtitle: dest.name,
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: qCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Contoh: Apakah tersedia area parkir bus wisata?',
            ),
          ),
          const SizedBox(height: 16),
          LikaButton(
            label: 'Simpan Pertanyaan',
            onPressed: () async {
              if (qCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pertanyaan tidak boleh kosong.'),
                  ),
                );
                return;
              }
              await ref
                  .read(agroTourismProvider.notifier)
                  .addDiscussionQuestion(dest.id, qCtrl.text);
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              setState(() => _tabIndex = 3);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(agroTourismProvider);
    final market = ref.watch(marketProvider);
    final dest = state.destinations.firstWhere(
      (d) => d.id == widget.destinationId,
      orElse: () => state.destinations.first,
    );
    final isFav = state.favoriteIds.contains(dest.id);
    final reviews = state.reviewsFor(dest);
    final faqs = state.discussionsFor(dest);
    final animDuration = AppMotion.durationOrZero(context, AppMotion.fast);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 248,
            pinned: true,
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.inkPrimary,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: LikaIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Kembali',
                style: LikaIconButtonStyle.translucent,
                onPressed: () => context.pop(),
              ),
            ),
            title: Text(
              dest.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: LikaIconButton(
                  icon: Icons.share_outlined,
                  tooltip: 'Bagikan info paket',
                  style: LikaIconButtonStyle.translucent,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Info ${dest.packageTitle} (${CurrencyFormatter.formatRp(dest.price)}) siap dibagikan',
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
                child: LikaIconButton(
                  icon: isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  iconColor:
                      isFav ? AppColors.accentOrange : AppColors.inkPrimary,
                  tooltip: isFav ? 'Hapus dari favorit' : 'Simpan ke favorit',
                  style: LikaIconButtonStyle.translucent,
                  onPressed: () => ref
                      .read(agroTourismProvider.notifier)
                      .toggleFavorite(dest.id),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    itemCount: dest.galleryAssets.length,
                    onPageChanged: (i) => setState(() => _photoIndex = i),
                    itemBuilder: (context, index) => Image.asset(
                      dest.galleryAssets[index],
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                  Positioned(
                    right: 14,
                    bottom: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        borderRadius: AppRadii.pillRadius,
                      ),
                      child: Text(
                        '${_photoIndex + 1}/${dest.galleryAssets.length}',
                        style: AppTypography.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ResponsiveContent(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const StatusBadge(
                        label: 'BEST SELLER',
                        backgroundColor: AppColors.tileOrangeBg,
                        textColor: AppColors.accentOrange,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: AppColors.accentAmber,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${dest.rating} (${dest.reviewCountLabel})',
                            style: AppTypography.bodySm,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(dest.packageTitle, style: AppTypography.headingLg),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(dest.location, style: AppTypography.bodySm),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${CurrencyFormatter.formatRp(dest.price)} / orang',
                    style: AppTypography.headingMd.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Scrollable Pill Sub-Tabs
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_tabs.length, (i) {
                        final active = _tabIndex == i;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(_tabs[i]),
                            selected: active,
                            showCheckmark: false,
                            selectedColor: AppColors.primary,
                            backgroundColor: AppColors.surfaceMuted,
                            labelStyle: AppTypography.label.copyWith(
                              color:
                                  active ? Colors.white : AppColors.inkPrimary,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: AppRadii.pillRadius,
                              side: BorderSide.none,
                            ),
                            onSelected: (_) => setState(() => _tabIndex = i),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Duration & Capacity Info Tiles
                  Row(
                    children: [
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.access_time_rounded,
                          iconBg: AppColors.tileGreenBg,
                          iconColor: AppColors.primary,
                          label: 'DURASI',
                          value: dest.duration,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _InfoTile(
                          icon: Icons.people_outline_rounded,
                          iconBg: AppColors.tileOrangeBg,
                          iconColor: AppColors.accentOrange,
                          label: 'KAPASITAS',
                          value: dest.minCapacity,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  AnimatedSwitcher(
                    duration: animDuration,
                    child: _buildTabBody(dest, reviews, faqs),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.borderHairline)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              _MiniIconAction(
                icon: LucideIcons.shoppingCart,
                label: 'KERANJANG',
                badgeCount: market.totalItems,
                onTap: () => context.push(RoutePaths.marketCart),
              ),
              const SizedBox(width: 12),
              _MiniIconAction(
                icon: LucideIcons.messageSquare,
                label: 'DIGRO',
                onTap: () => context.push(RoutePaths.agroAi),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LikaButton(
                  label: 'Pesan Sekarang',
                  isPill: true,
                  onPressed: () =>
                      context.push(RoutePaths.agroPaymentPath(dest.id)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabBody(
    AgroDestination dest,
    List<TourReview> reviews,
    List<TourFaq> faqs,
  ) {
    if (_tabIndex == 1) {
      return Column(
        key: const ValueKey('tab_fasilitas'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Fasilitas Paket', style: AppTypography.headingSm),
          const SizedBox(height: 12),
          ...dest.facilities.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppColors.tileGreenBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(f, style: AppTypography.bodyMd)),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (_tabIndex == 2) {
      return Column(
        key: const ValueKey('tab_ulasan'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Ulasan Pengunjung (${reviews.length})',
                  style: AppTypography.headingSm,
                ),
              ),
              LikaButton(
                label: '+ Tulis Ulasan',
                variant: LikaButtonVariant.secondary,
                size: LikaButtonSize.compact,
                isFullWidth: false,
                onPressed: () => _openAddReviewSheet(dest),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...reviews.map(_buildReviewItem),
        ],
      );
    }

    if (_tabIndex == 3) {
      return Column(
        key: const ValueKey('tab_diskusi'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pertanyaan & Diskusi', style: AppTypography.headingSm),
          const SizedBox(height: 10),
          ...faqs.map(
            (faq) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: LikaCard(
                color: AppColors.surfaceMuted,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('T: ${faq.question}', style: AppTypography.label),
                    const SizedBox(height: 6),
                    Text('J: ${faq.answer}', style: AppTypography.bodySm),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: LikaButton(
                  label: 'Tanya Pengelola',
                  variant: LikaButtonVariant.outline,
                  size: LikaButtonSize.compact,
                  onPressed: () => _openAskQuestionSheet(dest),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: LikaButton(
                  label: 'Tanya Digro AI',
                  variant: LikaButtonVariant.secondary,
                  size: LikaButtonSize.compact,
                  onPressed: () => context.push(RoutePaths.agroAi),
                ),
              ),
            ],
          ),
        ],
      );
    }

    // Tab 0: Tentang Paket
    return Column(
      key: const ValueKey('tab_tentang'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tentang Paket', style: AppTypography.headingSm),
        const SizedBox(height: 8),
        Text(dest.description, style: AppTypography.bodySm),
        const SizedBox(height: 18),
        Text('Fasilitas', style: AppTypography.headingSm),
        const SizedBox(height: 10),
        ...dest.facilities.map(
          (f) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.tileGreenBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(f, style: AppTypography.bodyMd)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Text('Ulasan Pengunjung', style: AppTypography.headingSm),
            ),
            LikaButton(
              label: 'Lihat Semua',
              variant: LikaButtonVariant.text,
              size: LikaButtonSize.compact,
              isFullWidth: false,
              onPressed: () => setState(() => _tabIndex = 2),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...reviews.take(2).map(_buildReviewItem),
        const SizedBox(height: 8),
        Text('Pertanyaan Populer', style: AppTypography.headingSm),
        const SizedBox(height: 10),
        ...faqs.take(2).map(
          (faq) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LikaCard(
              color: AppColors.surfaceMuted,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('T: ${faq.question}', style: AppTypography.label),
                  const SizedBox(height: 6),
                  Text('J: ${faq.answer}', style: AppTypography.bodySm),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        LikaButton(
          label: 'Tanya Penyelenggara',
          variant: LikaButtonVariant.outline,
          size: LikaButtonSize.compact,
          onPressed: () => _openAskQuestionSheet(dest),
        ),
      ],
    );
  }

  Widget _buildReviewItem(TourReview r) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.tileGreenBg,
                child: Text(
                  r.author.isNotEmpty ? r.author[0].toUpperCase() : 'S',
                  style: AppTypography.label.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.author, style: AppTypography.label),
                    Row(
                      children: List.generate(
                        r.rating,
                        (_) => const Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: AppColors.accentAmber,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(r.timeAgo, style: AppTypography.caption),
            ],
          ),
          const SizedBox(height: 8),
          Text(r.comment, style: AppTypography.bodySm),
          if (r.photos.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: r.photos
                  .map(
                    (p) => LikaAssetImage(
                      asset: p,
                      width: 72,
                      height: 72,
                      borderRadius: 10,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.caption.copyWith(fontSize: 10)),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.label,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniIconAction extends StatelessWidget {
  const _MiniIconAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: AppColors.inkSecondary),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: AppTypography.caption.copyWith(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            if (badgeCount > 0)
              Positioned(
                right: 0,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.accentOrange,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$badgeCount',
                    style: AppTypography.caption.copyWith(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Booking payment method screen with responsive width & voucher selection.
class PaymentMethodScreen extends ConsumerStatefulWidget {
  const PaymentMethodScreen({super.key, required this.destinationId});

  final String destinationId;

  @override
  ConsumerState<PaymentMethodScreen> createState() =>
      _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends ConsumerState<PaymentMethodScreen> {
  int _visitors = 2;
  String _selectedMethod = 'QRIS';
  DateTime _visitDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedPromoId;

  static const List<({String name, String subtitle, IconData icon})> _methods =
      [
    (
      name: 'QRIS',
      subtitle: 'GoPay, OVO, DANA, ShopeePay (Simulasi Offline)',
      icon: Icons.qr_code_2_rounded,
    ),
    (
      name: 'E-wallet',
      subtitle: 'Dompet digital instan (Simulasi Offline)',
      icon: LucideIcons.wallet,
    ),
    (
      name: 'Transfer Bank',
      subtitle: 'Virtual Account Bank Nasional (Simulasi Offline)',
      icon: LucideIcons.landmark,
    ),
  ];

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null && mounted) {
      setState(() => _visitDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final agroState = ref.watch(agroTourismProvider);
    final destinations = agroState.destinations;
    final dest = destinations.firstWhere(
      (d) => d.id == widget.destinationId,
      orElse: () => destinations.first,
    );

    final claimedPromos = agroState.claimedPromos;
    final appliedPromo = _selectedPromoId == null
        ? null
        : claimedPromos
            .where((p) => p.id == _selectedPromoId)
            .cast<PromoOffer?>()
            .firstOrNull;

    final subtotal = dest.price * _visitors;
    final discount = appliedPromo == null
        ? 0
        : (subtotal * appliedPromo.discountPercent ~/ 100);
    final total = (subtotal - discount).clamp(0, subtotal);

    final dateStr =
        '${_visitDate.day.toString().padLeft(2, '0')}/${_visitDate.month.toString().padLeft(2, '0')}/${_visitDate.year}';

    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Metode Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LikaCard(
                  child: Row(
                    children: [
                      LikaAssetImage(
                        asset: dest.imageAsset,
                        width: 68,
                        height: 68,
                        borderRadius: 12,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dest.packageTitle,
                              style: AppTypography.headingSm,
                            ),
                            const SizedBox(height: 4),
                            Text(dest.location, style: AppTypography.caption),
                            const SizedBox(height: 6),
                            Text(
                              '${CurrencyFormatter.formatRp(dest.price)} / orang',
                              style: AppTypography.label.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LikaCard(
                  onTap: _pickDate,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tanggal Kunjungan',
                              style: AppTypography.caption,
                            ),
                            Text(dateStr, style: AppTypography.headingSm),
                          ],
                        ),
                      ),
                      Text(
                        'Ubah',
                        style: AppTypography.label.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LikaCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Jumlah Pengunjung',
                          style: AppTypography.headingSm,
                        ),
                      ),
                      IconButton(
                        onPressed: _visitors > 1
                            ? () => setState(() => _visitors--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                      ),
                      Text('$_visitors', style: AppTypography.headingMd),
                      IconButton(
                        onPressed: () => setState(() => _visitors++),
                        icon: const Icon(
                          Icons.add_circle_outline_rounded,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (claimedPromos.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Pakai Voucher Tersimpan', style: AppTypography.headingSm),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: claimedPromos
                        .map(
                          (p) => ChoiceChip(
                            label: Text('${p.code} (-${p.discountPercent}%)'),
                            selected: _selectedPromoId == p.id,
                            onSelected: (val) => setState(
                              () => _selectedPromoId = val ? p.id : null,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 18),
                Text(
                  'Metode Pembayaran (Simulasi Offline)',
                  style: AppTypography.headingSm,
                ),
                const SizedBox(height: 10),
                ..._methods.map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: LikaCard(
                      borderColor: _selectedMethod == m.name
                          ? AppColors.primaryBright
                          : AppColors.borderHairline,
                      onTap: () => setState(() => _selectedMethod = m.name),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.tileGreenBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(m.icon, color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.name, style: AppTypography.label),
                                Text(m.subtitle, style: AppTypography.caption),
                              ],
                            ),
                          ),
                          Icon(
                            _selectedMethod == m.name
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: _selectedMethod == m.name
                                ? AppColors.primary
                                : AppColors.inkMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                LikaCard(
                  color: AppColors.surfaceMuted,
                  child: Column(
                    children: [
                      if (discount > 0) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Subtotal', style: AppTypography.bodySm),
                            Text(
                              CurrencyFormatter.formatRp(subtotal),
                              style: AppTypography.bodySm,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Diskon Voucher',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            Text(
                              '-${CurrencyFormatter.formatRp(discount)}',
                              style: AppTypography.label.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Total Pembayaran',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyMd,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            CurrencyFormatter.formatRp(total),
                            style: AppTypography.headingMd.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SafeArea(
                  top: false,
                  child: LikaButton(
                    label: 'Konfirmasi Booking (Simulasi)',
                    onPressed: () async {
                      final userName =
                          ref.read(authSessionProvider).user?.name ??
                              'Sobat Agro';
                      final resi =
                          'LIKA-TOUR-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
                      await ref.read(ordersProvider.notifier).addOrder(
                            LikaOrder(
                              resiCode: resi,
                              title: dest.packageTitle,
                              category: 'Agro Tourism',
                              recipientName: userName,
                              recipientRole: 'Pengunjung ($_visitors Orang)',
                              destinationAddress: dest.location,
                              originLabel: 'E-Ticket Agrowisata LIKA',
                              driverStatus: 'E-Tiket lokal siap untuk $dateStr',
                              etaLabel: 'Kunjungan: $dateStr',
                              totalPrice: total,
                              weightLabel: '$_visitors Tiket',
                              imageAsset: dest.imageAsset,
                              status: OrderStatus.confirmed,
                              progress: 0.9,
                              paymentMethod:
                                  '$_selectedMethod (Simulasi Offline)',
                            ),
                          );
                      if (!context.mounted) return;
                      context.go(RoutePaths.agroBookingSuccess);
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

/// Booking success confirmation screen.
class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = AppMotion.reduceMotion(context);
    final badge = Container(
      width: 96,
      height: 96,
      decoration: const BoxDecoration(
        color: AppColors.tileGreenBg,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.confirmation_number_rounded,
        size: 50,
        color: AppColors.primaryBright,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ResponsiveContent(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              reduceMotion
                  ? badge
                  : TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.72, end: 1.0),
                      duration: AppMotion.entrance,
                      curve: AppMotion.emphasized,
                      builder: (context, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: badge,
                    ),
              const SizedBox(height: 24),
              Text(
                'Pemesanan Wisata Berhasil!',
                style: AppTypography.headingLg,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'E-Tiket agrowisata (simulasi offline) sudah tersimpan di menu Pesanan. Tunjukkan kode booking saat tiba di kebun.',
                style: AppTypography.bodySm,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              LikaButton(
                label: 'Lihat di Pesanan',
                onPressed: () => context.go(RoutePaths.pesanan),
              ),
              const SizedBox(height: 12),
              LikaButton(
                label: 'Kembali ke Beranda',
                variant: LikaButtonVariant.outline,
                onPressed: () => context.go(RoutePaths.beranda),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
