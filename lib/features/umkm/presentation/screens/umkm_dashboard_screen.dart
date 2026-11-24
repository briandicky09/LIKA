import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';
import '../../../orders/presentation/providers/orders_provider.dart';

/// UMKM Dashboard screen matching Figma node 4:2258 ("UMKM Kita").
class UmkmDashboardScreen extends ConsumerWidget {
  const UmkmDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(ordersProvider);
    final auth = ref.watch(authSessionProvider);
    final currentOrder = orders.firstWhere(
      (o) => o.status == OrderStatus.inTransit,
      orElse: () => orders.first,
    );

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
          children: [
            Row(
              children: [
                Text(
                  'Umkm Dashboard',
                  style: AppTypography.headingLg.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Keluar Akun',
                  onPressed: () async {
                    await ref.read(authSessionProvider.notifier).signOut();
                    if (context.mounted) {
                      context.go(RoutePaths.welcome);
                    }
                  },
                  icon: const Icon(
                    LucideIcons.logOut,
                    color: AppColors.inkSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Delivery Location Row
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.accentOrange,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PENGIRIMAN KE',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.accentBrown,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        'Apel Cak Ka Trawas, Mojokerto',
                        style: AppTypography.headingSm,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Bento Action Cards: Pesanan Baru & Lacak Pesanan
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => context.go(RoutePaths.pasar),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      height: 164,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF2CE20E), Color(0xFF0A8F1A)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Icon(
                            LucideIcons.shoppingCart,
                            color: Colors.white,
                            size: 28,
                          ),
                          Text(
                            'Pesanan\nBaru',
                            style: AppTypography.headingMd.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: InkWell(
                    onTap: () => context.push(
                      RoutePaths.orderTrackingPath(currentOrder.resiCode),
                    ),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      height: 164,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDE8E6),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF6D5CC),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              LucideIcons.searchCheck,
                              color: AppColors.accentBrown,
                              size: 22,
                            ),
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Text(
                                  'Lacak\nPesanan',
                                  style: AppTypography.headingMd.copyWith(
                                    color: AppColors.accentBrown,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.accentBrown,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Pesanan Saat Ini Section
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pesanan Saat Ini',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.headingMd,
                  ),
                ),
                TextButton(
                  onPressed: () => context.go(RoutePaths.pesanan),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'LIHAT SEMUA',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.accentBrown,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            LikaCard(
              onTap: () => context.push(
                RoutePaths.orderTrackingPath(currentOrder.resiCode),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          currentOrder.imageAsset,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'RESI: ${currentOrder.resiCode}',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.accentBrown,
                                fontWeight: FontWeight.w700,
                                fontSize: 10.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              currentOrder.title.toUpperCase(),
                              style: AppTypography.headingSm.copyWith(
                                color: AppColors.accentBrown,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusBadge(
                        label: currentOrder.status == OrderStatus.completed
                            ? 'SELESAI'
                            : 'SEDANG\nTRANSIT',
                        backgroundColor: AppColors.warningBg,
                        textColor: AppColors.warningText,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: currentOrder.progress,
                      minHeight: 6,
                      backgroundColor: const Color(0xFFF3E7E3),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.primaryBright,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Dari : ${currentOrder.originLabel}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.accentBrown,
                          ),
                        ),
                      ),
                      Text(
                        currentOrder.etaLabel,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.accentBrown,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Signed-in User Summary Card
            if (auth.user != null)
              LikaCard(
                color: AppColors.surfaceMuted,
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Text(
                        auth.user!.name[0].toUpperCase(),
                        style: AppTypography.label.copyWith(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(auth.user!.name, style: AppTypography.headingSm),
                          Text(auth.user!.email, style: AppTypography.caption),
                        ],
                      ),
                    ),
                    const StatusBadge(label: 'Mitra UMKM'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
