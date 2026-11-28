import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/lika_image.dart';
import '../../../../core/widgets/offline_aware_map.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/status_badge.dart';
import '../providers/orders_provider.dart';

enum _OrderFilter { all, active, completed }

/// Mobile-first Orders list screen with clean AppBar, filter pills, and docked spacing.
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

    final animDuration = AppMotion.durationOrZero(context, AppMotion.fast);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        centerTitle: false,
        title: const Text('Pesanan Saya'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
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
          const Divider(height: 1),
          Expanded(
            child: AnimatedSwitcher(
              duration: animDuration,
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
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      itemCount: filtered.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final order = filtered[index];
                        final isDone = order.status == OrderStatus.completed;
                        return ResponsiveContent(
                          child: LikaCard(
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
                                    LikaAssetImage(
                                      asset: order.imageAsset,
                                      width: 64,
                                      height: 64,
                                      borderRadius: 14,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'RESI: ${order.resiCode}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                AppTypography.caption.copyWith(
                                              color: AppColors.accentBrown,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            order.title,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.headingSm,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            order.driverStatus,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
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
        borderRadius: AppRadii.pillRadius,
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.borderSubtle,
        ),
      ),
      onSelected: (_) => onTap(),
    );
  }
}

/// Mobile-first Order Tracking screen replacing rigid flex-5/flex-6 split
/// with proportional OfflineAwareMap + Vertical Mobile Timeline + Sticky CTA.
class OrderTrackingScreen extends ConsumerWidget {
  const OrderTrackingScreen({super.key, required this.resiCode});

  final String resiCode;

  Future<void> _confirmReceipt(
    BuildContext context,
    WidgetRef ref,
    LikaOrder order,
  ) async {
    final agreed = await AppDialog.confirm(
      context,
      title: 'Konfirmasi Penerimaan?',
      message:
          'Tandai pesanan "${order.title}" (${order.resiCode}) sebagai sudah diterima?',
      confirmLabel: 'Ya, Diterima',
      icon: LucideIcons.packageCheck,
    );
    if (!agreed) return;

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
    final mapHeight =
        AppBreakpoints.isTablet(MediaQuery.sizeOf(context).width) ? 280.0 : 220.0;

    const courierPoint = LatLng(-7.7685, 112.5731);
    const destPoint = LatLng(-7.6619, 112.5872);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Lacak Pesanan'),
        actions: [
          IconButton(
            tooltip: 'Salin nomor resi',
            icon: const Icon(LucideIcons.copy, size: 19),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: order.resiCode));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Resi ${order.resiCode} disalin.')),
              );
            },
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Proportional Offline-first Map Card
                ClipRRect(
                  borderRadius: AppRadii.cardRadius,
                  child: SizedBox(
                    height: mapHeight,
                    child: OfflineAwareMap(
                      initialCenter: const LatLng(-7.715, 112.58),
                      initialZoom: 11.4,
                      offlineLabel: 'Rute Simulasi Offline • Batu – Trawas',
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
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: isDone
                                      ? AppColors.primary
                                      : AppColors.primaryBright,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                ),
                                child: Icon(
                                  isDone
                                      ? Icons.check_rounded
                                      : LucideIcons.truck,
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
                                  borderRadius: AppRadii.pillRadius,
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
                          width: 38,
                          height: 38,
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
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Resi & Status Header Card
                LikaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'KODE RESI',
                                style: AppTypography.caption.copyWith(
                                  letterSpacing: 0.8,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(order.resiCode, style: AppTypography.headingMd),
                            ],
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
                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          LikaAssetImage(
                            asset: order.imageAsset,
                            width: 52,
                            height: 52,
                            borderRadius: 12,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(order.title, style: AppTypography.headingSm),
                                const SizedBox(height: 2),
                                Text(
                                  '${order.weightLabel} • ${CurrencyFormatter.formatRp(order.totalPrice)}',
                                  style: AppTypography.label.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Mobile-First Vertical Timeline Card
                LikaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status Perjalanan', style: AppTypography.headingSm),
                      const SizedBox(height: 14),
                      _VerticalTimeline(order: order, isDone: isDone),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Recipient & Digro shortcut
                LikaCard(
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
                            Text(order.recipientRole, style: AppTypography.caption),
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

                // Delivery Address Card
                LikaCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.primary,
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
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              order.destinationAddress,
                              style: AppTypography.label,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Asal: ${order.originLabel} • ${order.paymentMethod}',
                              style: AppTypography.caption,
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
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.borderHairline)),
        ),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxContentWidth,
            ),
            child: LikaButton(
              label: isDone
                  ? 'Pesanan Sudah Diterima'
                  : 'Konfirmasi Penerimaan',
              variant: LikaButtonVariant.success,
              isPill: true,
              onPressed:
                  isDone ? null : () => _confirmReceipt(context, ref, order),
            ),
          ),
        ),
      ),
    );
  }
}

class _VerticalTimeline extends StatelessWidget {
  const _VerticalTimeline({required this.order, required this.isDone});

  final LikaOrder order;
  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final steps = [
      (
        title: 'Pesanan Dibuat',
        desc: 'Pesanan lokal dicatat dan pembayaran simulasi terverifikasi.',
        done: true,
        current: false,
      ),
      (
        title: 'Disiapkan Mitra Kebun',
        desc: '${order.originLabel} menyiapkan paket panen / e-tiket.',
        done: true,
        current: false,
      ),
      (
        title: 'Simulasi Pengiriman',
        desc: order.driverStatus,
        done: true,
        current: !isDone,
      ),
      (
        title: 'Pesanan Diterima',
        desc: isDone
            ? 'Penerimaan sudah dikonfirmasi oleh ${order.recipientName}.'
            : 'Ketuk Konfirmasi Penerimaan setelah paket / tiket diterima.',
        done: isDone,
        current: false,
      ),
    ];

    return Column(
      children: List.generate(steps.length, (i) {
        final step = steps[i];
        final isLast = i == steps.length - 1;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 24,
                child: Column(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: step.done
                            ? (step.current
                                ? AppColors.accentOrange
                                : AppColors.primaryBright)
                            : AppColors.surfaceMuted,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: step.done
                              ? Colors.transparent
                              : AppColors.borderSubtle,
                        ),
                      ),
                      child: Icon(
                        step.current
                            ? LucideIcons.truck
                            : (step.done ? Icons.check_rounded : Icons.circle),
                        size: step.done ? 13 : 8,
                        color: step.done ? Colors.white : AppColors.inkMuted,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: steps[i + 1].done
                              ? AppColors.primaryBright
                              : AppColors.borderSubtle,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title,
                        style: AppTypography.label.copyWith(
                          color: step.done
                              ? AppColors.inkPrimary
                              : AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(step.desc, style: AppTypography.caption),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
