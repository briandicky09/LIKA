import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/offline_aware_map.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/orders_provider.dart';

enum _OrderFilter { all, active, completed }

/// Orders list screen with Active / Completed filter tabs.
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  _OrderFilter _filter = _OrderFilter.all;

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final activeCount =
        orders.where((o) => o.status != OrderStatus.completed).length;
    final completedCount =
        orders.where((o) => o.status == OrderStatus.completed).length;

    final filtered = orders.where((o) {
      switch (_filter) {
        case _OrderFilter.all:
          return true;
        case _OrderFilter.active:
          return o.status != OrderStatus.completed;
        case _OrderFilter.completed:
          return o.status == OrderStatus.completed;
      }
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('Pesanan Saya')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterPill(
                    label: 'Semua (${orders.length})',
                    selected: _filter == _OrderFilter.all,
                    onTap: () => setState(() => _filter = _OrderFilter.all),
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Aktif ($activeCount)',
                    selected: _filter == _OrderFilter.active,
                    onTap: () => setState(() => _filter = _OrderFilter.active),
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Selesai ($completedCount)',
                    selected: _filter == _OrderFilter.completed,
                    onTap: () =>
                        setState(() => _filter = _OrderFilter.completed),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: filtered.isEmpty
                  ? AppEmptyState(
                      key: ValueKey('empty_${_filter.name}'),
                      icon: LucideIcons.receiptText,
                      title: _filter == _OrderFilter.completed
                          ? 'Belum Ada Pesanan Selesai'
                          : 'Belum Ada Pesanan',
                      subtitle:
                          'Pesan tiket kebun atau komoditas segar di Pasar Rakyat untuk melihat aktivitas pesanan.',
                      action: LikaButton(
                        label: 'Belanja di Pasar',
                        isFullWidth: false,
                        onPressed: () => context.go(RoutePaths.pasar),
                      ),
                    )
                  : ListView.separated(
                      key: ValueKey('list_${_filter.name}_${filtered.length}'),
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 108),
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final order = filtered[index];
                        final isDone = order.status == OrderStatus.completed;
                        return LikaCard(
                          onTap: () => context.push(
                            RoutePaths.orderTrackingPath(order.resiCode),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: Wrap(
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'RESI: ${order.resiCode}',
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.accentBrown,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          order.title,
                                          style: AppTypography.headingSm,
                                        ),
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
                                  Expanded(
                                    child: Text(
                                      CurrencyFormatter.formatRp(
                                        order.totalPrice,
                                      ),
                                      style: AppTypography.headingSm.copyWith(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  LikaButton(
                                    label: 'Detail & Lacak',
                                    variant: LikaButtonVariant.secondary,
                                    size: LikaButtonSize.compact,
                                    isFullWidth: false,
                                    icon: LucideIcons.mapPin,
                                    onPressed: () => context.push(
                                      RoutePaths.orderTrackingPath(
                                        order.resiCode,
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
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.surface,
      labelStyle: AppTypography.label.copyWith(
        color: selected ? Colors.white : AppColors.inkPrimary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.borderSubtle,
        ),
      ),
      onSelected: (_) => onTap(),
    );
  }
}

/// Order Tracking screen matching Figma node 4:2462 ("Lacak Pesanan") with OfflineAwareMap.
class OrderTrackingScreen extends ConsumerWidget {
  const OrderTrackingScreen({super.key, required this.resiCode});

  final String resiCode;

  Future<void> _confirmReceipt(
    BuildContext context,
    WidgetRef ref,
    LikaOrder order,
  ) async {
    final agreed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Penerimaan?'),
        content: Text(
          'Tandai pesanan "${order.title}" (${order.resiCode}) sebagai sudah diterima?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Belum'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Ya, Sudah Diterima'),
          ),
        ],
      ),
    );
    if (agreed != true) return;

    final updated =
        await ref.read(ordersProvider.notifier).confirmReceipt(order.resiCode);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated
              ? 'Penerimaan pesanan dikonfirmasi!'
              : 'Pesanan ini sudah dikonfirmasi sebelumnya.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final order = orders.firstWhere(
      (o) => o.resiCode == resiCode,
      orElse: () => orders.first,
    );
    final isDone = order.status == OrderStatus.completed;

    const courierPoint = LatLng(-7.7685, 112.5731);
    const destPoint = LatLng(-7.6619, 112.5872);

    return Scaffold(
      body: Column(
        children: [
          // Offline-first Map Half
          Expanded(
            flex: 5,
            child: OfflineAwareMap(
              initialCenter: const LatLng(-7.715, 112.58),
              initialZoom: 11.4,
              offlineLabel: 'Rute Simulasi Offline • Batu – Trawas',
              topLeftOverlay: LikaIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Kembali',
                onPressed: () => context.pop(),
              ),
              polylines: [
                Polyline(
                  points: const [courierPoint, destPoint],
                  color: AppColors.primary,
                  strokeWidth: 4,
                ),
              ],
              markers: [
                Marker(
                  point: isDone ? destPoint : courierPoint,
                  width: 116,
                  height: 82,
                  child: Column(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isDone
                              ? AppColors.primary
                              : AppColors.primaryBright,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: Icon(
                          isDone ? Icons.check_rounded : LucideIcons.truck,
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
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        child: Text(
                          isDone ? 'Tiba' : 'Simulasi Rute',
                          style: AppTypography.caption.copyWith(
                            color: isDone
                                ? AppColors.primary
                                : AppColors.accentOrange,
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
                          color: Colors.black.withValues(alpha: 0.16),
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
          ),

          // Bottom Sheet Card matching Figma
          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                    const SizedBox(height: 14),

                    // Local Status Timeline
                    _StatusTimeline(isDone: isDone),
                    const SizedBox(height: 14),

                    // Recipient Card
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
                              order.recipientName.isNotEmpty
                                  ? order.recipientName[0].toUpperCase()
                                  : 'S',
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
                          LikaIconButton(
                            icon: LucideIcons.messageSquareText,
                            tooltip: 'Tanya Digro',
                            style: LikaIconButtonStyle.tinted,
                            onPressed: () => context.push(RoutePaths.agroAi),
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
                                  CurrencyFormatter.formatRp(order.totalPrice),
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
                                  'BERAT / JUMLAH',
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
                                  'ALAMAT PENGIRIMAN / LOKASI',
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
                      label: isDone
                          ? 'Pesanan Sudah Diterima'
                          : 'Konfirmasi Penerimaan',
                      variant: LikaButtonVariant.success,
                      isPill: true,
                      onPressed: isDone
                          ? null
                          : () => _confirmReceipt(context, ref, order),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusTimeline extends StatelessWidget {
  const _StatusTimeline({required this.isDone});

  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final steps = [
      (label: 'Dibuat', active: true),
      (label: 'Disiapkan', active: true),
      (label: 'Transit', active: true),
      (label: 'Diterima', active: isDone),
    ];

    return Row(
      children: List.generate(steps.length, (i) {
        final s = steps[i];
        return Expanded(
          child: Row(
            children: [
              Column(
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: s.active
                          ? AppColors.primaryBright
                          : AppColors.borderSubtle,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 12,
                      color: s.active ? Colors.white : AppColors.inkMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.label,
                    style: AppTypography.caption.copyWith(
                      fontSize: 10,
                      color:
                          s.active ? AppColors.primary : AppColors.inkMuted,
                      fontWeight:
                          s.active ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
              if (i < steps.length - 1)
                Expanded(
                  child: Container(
                    height: 2,
                    margin: const EdgeInsets.only(bottom: 16),
                    color: steps[i + 1].active
                        ? AppColors.primaryBright
                        : AppColors.borderSubtle,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
