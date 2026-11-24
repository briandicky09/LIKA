import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/status_badge.dart';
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

class _PackageDetailScreenState extends ConsumerState<PackageDetailScreen>
    with SingleTickerProviderStateMixin {
  int _photoIndex = 0;
  int _tabIndex = 0;

  static const List<String> _tabs = [
    'Tentang Paket',
    'Fasilitas',
    'Ulasan',
    'Diskusi',
  ];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(agroTourismProvider);
    final dest = state.destinations.firstWhere(
      (d) => d.id == widget.destinationId,
      orElse: () => state.destinations.first,
    );
    final isFav = state.favoriteIds.contains(dest.id);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Dashboard Lokasi'),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Tautan ${dest.packageTitle} disalin')),
              );
            },
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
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
                          Text(
                            '${dest.rating} (${dest.reviewCountLabel})',
                            style: AppTypography.bodySm,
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
                          Text(dest.location, style: AppTypography.bodySm),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Sub-navigation Tabs
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(_tabs.length, (i) {
                          final active = _tabIndex == i;
                          return GestureDetector(
                            onTap: () => setState(() => _tabIndex = i),
                            child: Column(
                              children: [
                                Text(
                                  _tabs[i],
                                  style: AppTypography.label.copyWith(
                                    color: active
                                        ? AppColors.primary
                                        : AppColors.inkMuted,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  height: 2.5,
                                  width: 72,
                                  color: active
                                      ? AppColors.primary
                                      : Colors.transparent,
                                ),
                              ],
                            ),
                          );
                        }),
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

                      if (_tabIndex == 0 || _tabIndex == 1) ...[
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
                                Expanded(
                                  child: Text(f, style: AppTypography.bodyMd),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],

                      if (_tabIndex == 0 || _tabIndex == 2) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Text(
                              'Ulasan Pengunjung',
                              style: AppTypography.headingSm,
                            ),
                            const Spacer(),
                            Text(
                              'Lihat Semua',
                              style: AppTypography.label.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...dest.reviews.map(
                          (r) => Padding(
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
                                        r.author[0],
                                        style: AppTypography.label.copyWith(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            r.author,
                                            style: AppTypography.label,
                                          ),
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
                                    Text(
                                      r.timeAgo,
                                      style: AppTypography.caption,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(r.comment, style: AppTypography.bodySm),
                                if (r.photos.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Row(
                                    children: r.photos
                                        .map(
                                          (p) => Padding(
                                            padding: const EdgeInsets.only(
                                              right: 8,
                                            ),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: Image.asset(
                                                p,
                                                width: 72,
                                                height: 72,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],

                      if (_tabIndex == 0 || _tabIndex == 3) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Pertanyaan Populer',
                          style: AppTypography.headingSm,
                        ),
                        const SizedBox(height: 10),
                        ...dest.faqs.map(
                          (faq) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: LikaCard(
                              color: AppColors.surfaceMuted,
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'T: ${faq.question}',
                                    style: AppTypography.label,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'J: ${faq.answer}',
                                    style: AppTypography.bodySm,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        LikaButton(
                          label: 'Tanya Penyelenggara',
                          variant: LikaButtonVariant.outline,
                          height: 44,
                          onPressed: () => context.push(RoutePaths.agroAi),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Sticky Bottom Action Bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: const Border(
                top: BorderSide(color: AppColors.borderHairline),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  _MiniIconAction(
                    icon: LucideIcons.shoppingCart,
                    label: 'KERANJANG',
                    onTap: () => context.go(RoutePaths.pasar),
                  ),
                  const SizedBox(width: 14),
                  _MiniIconAction(
                    icon: LucideIcons.messageSquare,
                    label: 'CHAT',
                    onTap: () => context.push(RoutePaths.agroAi),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: LikaButton(
                      label: 'Pesan Sekarang',
                      borderRadius: 999,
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
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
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
    );
  }
}

/// Booking payment method screen matching Figma node 4:2026.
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

  static const List<({String name, String subtitle, IconData icon})> _methods =
      [
    (
      name: 'QRIS',
      subtitle: 'GoPay, OVO, DANA, ShopeePay & Mobile Banking',
      icon: Icons.qr_code_2_rounded,
    ),
    (
      name: 'E-wallet',
      subtitle: 'Sambungkan dompet digital instan',
      icon: LucideIcons.wallet,
    ),
    (
      name: 'Transfer Bank',
      subtitle: 'BCA, Mandiri, BRI, BNI Virtual Account',
      icon: LucideIcons.landmark,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final destinations = ref.watch(agroTourismProvider).destinations;
    final dest = destinations.firstWhere(
      (d) => d.id == widget.destinationId,
      orElse: () => destinations.first,
    );
    final total = dest.price * _visitors;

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
          const SizedBox(height: 16),
          LikaCard(
            child: Row(
              children: [
                Text('Jumlah Pengunjung', style: AppTypography.headingSm),
                const Spacer(),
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
          const SizedBox(height: 18),
          Text('Metode Pembayaran', style: AppTypography.headingSm),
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
          const SizedBox(height: 18),
          LikaCard(
            color: AppColors.surfaceMuted,
            child: Row(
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
          ),
          const SizedBox(height: 20),
          LikaButton(
            label: 'Bayar Sekarang',
            onPressed: () {
              final resi =
                  'LIKA-TOUR-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
              ref.read(ordersProvider.notifier).addOrder(
                    LikaOrder(
                      resiCode: resi,
                      title: dest.packageTitle,
                      category: 'Agro Tourism',
                      recipientName: 'Sobat Agro',
                      recipientRole: 'Pengunjung ($_visitors Orang)',
                      destinationAddress: dest.location,
                      originLabel: 'E-Ticket Agrowisata LIKA',
                      driverStatus: 'E-Tiket siap digunakan di lokasi',
                      etaLabel: 'Jadwal fleksibel',
                      totalPrice: total,
                      weightLabel: '$_visitors Tiket',
                      imageAsset: dest.imageAsset,
                      status: OrderStatus.confirmed,
                      progress: 1.0,
                      paymentMethod: _selectedMethod,
                    ),
                  );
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
              Container(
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
              const SizedBox(height: 24),
              Text(
                'Pemesanan Wisata Berhasil!',
                style: AppTypography.headingLg,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'E-Tiket agrowisata sudah tersimpan di menu Pesanan. Tunjukkan kode booking saat tiba di kebun.',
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
