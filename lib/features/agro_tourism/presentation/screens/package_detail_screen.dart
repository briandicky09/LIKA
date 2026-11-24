import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';
import '../../../market/presentation/providers/market_provider.dart';
import '../../../orders/presentation/providers/orders_provider.dart';
import '../providers/agro_tourism_provider.dart';

/// Package detail screen matching Figma node 4:1815 ("Booking paket" / "Dashboard Lokasi").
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
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Tulis Ulasan Pengunjung', style: AppTypography.headingMd),
              const SizedBox(height: 8),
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
      ),
    );
  }

  void _openAskQuestionSheet(AgroDestination dest) {
    final qCtrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Tanya Pengelola Kebun', style: AppTypography.headingMd),
            const SizedBox(height: 10),
            TextField(
              controller: qCtrl,
              maxLines: 2,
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

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Dashboard Lokasi'),
        actions: [
          IconButton(
            tooltip: 'Bagikan info paket',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Info ${dest.packageTitle} (${CurrencyFormatter.formatRp(dest.price)}) siap dibagikan',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: isFav ? 'Hapus dari favorit' : 'Simpan ke favorit',
            onPressed: () => ref
                .read(agroTourismProvider.notifier)
                .toggleFavorite(dest.id),
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? AppColors.accentOrange : AppColors.inkPrimary,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                // Photo Carousel
                SizedBox(
                  height: 210,
                  child: Stack(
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
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(999),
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

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const StatusBadge(
                            label: 'BEST SELLER',
                            backgroundColor: AppColors.tileOrangeBg,
                            textColor: AppColors.accentOrange,
                          ),
                          const SizedBox(width: 10),
                          const Icon(
                            Icons.star_rounded,
                            size: 16,
                            color: AppColors.accentAmber,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${dest.rating} (${dest.reviewCountLabel})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySm,
                            ),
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
                            size: 15,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              dest.location,
                              style: AppTypography.bodySm,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Sub-navigation Tabs (Scrollable for small phones)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(_tabs.length, (i) {
                            final active = _tabIndex == i;
                            return Padding(
                              padding: const EdgeInsets.only(right: 18),
                              child: GestureDetector(
                                onTap: () => setState(() => _tabIndex = i),
                                child: Column(
                                  children: [
                                    Text(
                                      _tabs[i],
                                      style: AppTypography.label.copyWith(
                                        fontSize: 13,
                                        color: active
                                            ? AppColors.primary
                                            : AppColors.inkMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      height: 2.5,
                                      width: 72,
                                      color: active
                                          ? AppColors.primary
                                          : Colors.transparent,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const Divider(height: 1),
                      const SizedBox(height: 16),

                      // Duration & Capacity Info Boxes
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
                          const SizedBox(width: 12),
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
                        duration: const Duration(milliseconds: 200),
                        child: _buildTabBody(dest, reviews, faqs),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sticky Bottom Action Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
                  const SizedBox(width: 14),
                  _MiniIconAction(
                    icon: LucideIcons.messageSquare,
                    label: 'DIGRO',
                    onTap: () => context.push(RoutePaths.agroAi),
                  ),
                  const SizedBox(width: 14),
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
        ],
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

    // Tab 0: Tentang Paket (full overview matching Figma)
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
                    (p) => ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        p,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                      ),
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
                Text(value, style: AppTypography.label),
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
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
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

/// Booking payment method screen matching Figma node 4:2026 with date & voucher support.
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
        padding: const EdgeInsets.all(16),
        children: [
          LikaCard(
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    dest.imageAsset,
                    width: 68,
                    height: 68,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dest.packageTitle, style: AppTypography.headingSm),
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
                      Text('Tanggal Kunjungan', style: AppTypography.caption),
                      Text(dateStr, style: AppTypography.headingSm),
                    ],
                  ),
                ),
                Text(
                  'Ubah',
                  style: AppTypography.label.copyWith(color: AppColors.primary),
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
          Text('Metode Pembayaran (Simulasi Offline)',
              style: AppTypography.headingSm),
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
                    Text('Total Pembayaran', style: AppTypography.bodyMd),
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
          LikaButton(
            label: 'Konfirmasi Booking (Simulasi)',
            onPressed: () async {
              final userName =
                  ref.read(authSessionProvider).user?.name ?? 'Sobat Agro';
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
                      paymentMethod: '$_selectedMethod (Simulasi Offline)',
                    ),
                  );
              if (!context.mounted) return;
              context.go(RoutePaths.agroBookingSuccess);
            },
          ),
        ],
      ),
    );
  }
}

/// Booking success confirmation screen matching Figma node 4:2921.
class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.7, end: 1.0),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutBack,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Container(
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
                ),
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
