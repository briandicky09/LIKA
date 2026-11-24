import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/orders_provider.dart';

/// Orders list screen for both Pasar Rakyat & Agro Tourism bookings.
class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: orders.isEmpty
          ? AppEmptyState(
              icon: LucideIcons.receiptText,
              title: 'Belum Ada Pesanan',
              subtitle:
                  'Pesan tiket kebun atau komoditas segar di Pasar Rakyat untuk mulai melihat aktivitas.',
              action: LikaButton(
                label: 'Belanja di Pasar',
                onPressed: () => context.go(RoutePaths.pasar),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
              itemCount: orders.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final order = orders[index];
                final isDone = order.status == OrderStatus.completed;
                return LikaCard(
                  onTap: () => context.push(
                    RoutePaths.orderTrackingPath(order.resiCode),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          StatusBadge(
                            label: order.category,
                            backgroundColor: AppColors.tileGreenBg,
                            textColor: AppColors.primary,
                          ),
                          StatusBadge(
                            label: order.statusLabel,
                            backgroundColor: isDone
                                ? AppColors.successBg
                                : AppColors.transitBg,
                            textColor: isDone
                                ? AppColors.successText
                                : AppColors.transitText,
                            dotColor: isDone
                                ? AppColors.successText
                                : AppColors.accentOrange,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              order.imageAsset,
                              width: 64,
                              height: 64,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'RESI: ${order.resiCode}',
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.accentBrown,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(order.title, style: AppTypography.headingSm),
                                const SizedBox(height: 2),
                                Text(
                                  order.driverStatus,
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            CurrencyFormatter.formatRp(order.totalPrice),
                            style: AppTypography.headingSm.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () => context.push(
                              RoutePaths.orderTrackingPath(order.resiCode),
                            ),
                            icon: const Icon(
                              LucideIcons.mapPin,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            label: Text(
                              'Lacak',
                              style: AppTypography.label.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

/// Live Order Tracking screen matching Figma node 4:2462 ("Lacak Pesanan").
class OrderTrackingScreen extends ConsumerWidget {
  const OrderTrackingScreen({super.key, required this.resiCode});

  final String resiCode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final order = orders.firstWhere(
      (o) => o.resiCode == resiCode,
      orElse: () => orders.first,
    );

    const courierPoint = LatLng(-7.7685, 112.5731);
    const destPoint = LatLng(-7.6619, 112.5872);

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              // Interactive OSM Map Half
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    FlutterMap(
                      options: const MapOptions(
                        initialCenter: LatLng(-7.715, 112.58),
                        initialZoom: 11.4,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.lika.mobile',
                        ),
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: const [courierPoint, destPoint],
                              color: AppColors.primary,
                              strokeWidth: 4,
                            ),
                          ],
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: courierPoint,
                              width: 110,
                              height: 82,
                              child: Column(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryBright,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                    ),
                                    child: const Icon(
                                      LucideIcons.truck,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(999),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.14),
                                          blurRadius: 6,
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      order.status == OrderStatus.completed
                                          ? 'Tiba'
                                          : '12 min lagi',
                                      style: AppTypography.caption.copyWith(
                                        color: AppColors.accentOrange,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Marker(
                              point: destPoint,
                              width: 40,
                              height: 40,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.16),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.home_rounded,
                                  color: AppColors.accentBrown,
                                  size: 22,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_rounded),
                            onPressed: () => context.pop(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Sheet Card matching Figma
              Expanded(
                flex: 6,
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 42,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.borderSubtle,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'KODE RESI',
                                    style: AppTypography.caption.copyWith(
                                      letterSpacing: 0.8,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    order.resiCode,
                                    style: AppTypography.headingMd,
                                  ),
                                ],
                              ),
                            ),
                            StatusBadge(
                              label: order.statusLabel,
                              backgroundColor:
                                  order.status == OrderStatus.completed
                                      ? AppColors.successBg
                                      : AppColors.transitBg,
                              textColor: order.status == OrderStatus.completed
                                  ? AppColors.successText
                                  : AppColors.transitText,
                              dotColor: order.status == OrderStatus.completed
                                  ? AppColors.successText
                                  : AppColors.accentOrange,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Buyer / Courier Info Card
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 22,
                                backgroundColor: const Color(0xFFF6C89F),
                                child: Text(
                                  'CK',
                                  style: AppTypography.label.copyWith(
                                    color: AppColors.accentBrown,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.recipientName,
                                      style: AppTypography.headingSm,
                                    ),
                                    Text(
                                      order.recipientRole,
                                      style: AppTypography.caption,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => context.push(RoutePaths.agroAi),
                                icon: const Icon(
                                  LucideIcons.messageSquareText,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Total Harga & Berat Row
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceMuted,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'TOTAL HARGA',
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 10,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      CurrencyFormatter.formatRp(
                                        order.totalPrice,
                                      ),
                                      style: AppTypography.headingMd.copyWith(
                                        color: AppColors.accentBrown,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceMuted,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'BERAT',
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 10,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      order.weightLabel,
                                      style: AppTypography.headingMd,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Delivery Address Card
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(16),
                            border: const Border(
                              left: BorderSide(
                                color: AppColors.primaryBright,
                                width: 4,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                color: AppColors.inkSecondary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ALAMAT PENGIRIMAN',
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 10,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      order.destinationAddress,
                                      style: AppTypography.label,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        LikaButton(
                          label: order.status == OrderStatus.completed
                              ? 'Pesanan Sudah Diterima'
                              : 'Konfirmasi Penerimaan',
                          borderRadius: 999,
                          onPressed: order.status == OrderStatus.completed
                              ? null
                              : () {
                                  ref
                                      .read(ordersProvider.notifier)
                                      .confirmReceipt(order.resiCode);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Penerimaan pesanan dikonfirmasi!',
                                      ),
                                    ),
                                  );
                                },
                        ),
                      ],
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
