import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/storage/prefs_storage.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';
import '../../../orders/presentation/providers/orders_provider.dart';

/// UMKM Dashboard screen matching Figma node 4:2258 ("UMKM Kita") with derived local stats.
class UmkmDashboardScreen extends ConsumerStatefulWidget {
  const UmkmDashboardScreen({super.key});

  @override
  ConsumerState<UmkmDashboardScreen> createState() =>
      _UmkmDashboardScreenState();
}

class _UmkmDashboardScreenState extends ConsumerState<UmkmDashboardScreen> {
  Future<void> _editDeliveryAddress(String currentAddress) async {
    final ctrl = TextEditingController(text: currentAddress);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Alamat Pengiriman'),
        content: TextField(
          controller: ctrl,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: 'Contoh: Jl. Ijen No. 12, Malang',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (saved != null && saved.isNotEmpty) {
      await ref
          .read(sharedPreferencesProvider)
          .setString(StorageKeys.deliveryAddress, saved);
      if (mounted) setState(() {});
    }
  }

  Future<void> _editProfileSheet(AuthUser user) async {
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    await showModalBottomSheet<void>(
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
            Text('Ubah Profil Akun Demo', style: AppTypography.headingMd),
            const SizedBox(height: 14),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Nama Tampilan'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Nomor Telepon'),
            ),
            const SizedBox(height: 18),
            LikaButton(
              label: 'Simpan Perubahan',
              onPressed: () async {
                await ref.read(authSessionProvider.notifier).updateDemoProfile(
                      name: nameCtrl.text,
                      phone: phoneCtrl.text,
                    );
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
          'Sesi login demo akan ditutup dan kamu akan kembali ke halaman Welcome.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Keluar',
              style: TextStyle(color: AppColors.dangerText),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(authSessionProvider.notifier).signOut();
    if (mounted) context.go(RoutePaths.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final auth = ref.watch(authSessionProvider);
    final prefs = ref.watch(sharedPreferencesProvider);
    final deliveryAddr = prefs.getString(StorageKeys.deliveryAddress) ??
        'Apel Cak Ka Trawas, Mojokerto';

    final currentOrder = orders.firstWhere(
      (o) => o.status != OrderStatus.completed,
      orElse: () => orders.first,
    );

    final inProgressCount =
        orders.where((o) => o.status != OrderStatus.completed).length;
    final completedCount =
        orders.where((o) => o.status == OrderStatus.completed).length;
    final totalRevenue = orders.fold<int>(0, (sum, o) => sum + o.totalPrice);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Umkm Dashboard',
                    style: AppTypography.headingLg.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                LikaIconButton(
                  icon: LucideIcons.logOut,
                  tooltip: 'Keluar Akun',
                  style: LikaIconButtonStyle.destructive,
                  onPressed: _confirmLogout,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Delivery Location Row (tappable to update)
            LikaCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              onTap: () => _editDeliveryAddress(deliveryAddr),
              child: Row(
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
                          deliveryAddr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.headingSm,
                        ),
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
            const SizedBox(height: 16),

            // Derived Local Statistics 2x2 Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.15,
              children: [
                _StatCard(
                  label: 'Total Pesanan',
                  value: '${orders.length}',
                  color: AppColors.tileGreenBg,
                  textColor: AppColors.primary,
                ),
                _StatCard(
                  label: 'Dalam Proses',
                  value: '$inProgressCount',
                  color: AppColors.warningBg,
                  textColor: AppColors.warningText,
                ),
                _StatCard(
                  label: 'Pesanan Selesai',
                  value: '$completedCount',
                  color: AppColors.tileMintBg,
                  textColor: const Color(0xFF047857),
                ),
                _StatCard(
                  label: 'Nilai Transaksi',
                  value: CurrencyFormatter.formatRp(totalRevenue),
                  color: AppColors.tileOrangeBg,
                  textColor: AppColors.accentBrown,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Bento Action Cards: Pesanan Baru & Lacak Pesanan
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => context.go(RoutePaths.pasar),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      height: 150,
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
                      height: 150,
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
                            width: 44,
                            height: 44,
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
            const SizedBox(height: 22),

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
                LikaButton(
                  label: 'LIHAT SEMUA',
                  variant: LikaButtonVariant.text,
                  size: LikaButtonSize.compact,
                  isFullWidth: false,
                  onPressed: () => context.go(RoutePaths.pesanan),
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
                        label: currentOrder.statusLabel.toUpperCase(),
                        backgroundColor: currentOrder.status == OrderStatus.completed
                            ? AppColors.successBg
                            : AppColors.warningBg,
                        textColor: currentOrder.status == OrderStatus.completed
                            ? AppColors.successText
                            : AppColors.warningText,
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

            // Signed-in User Summary Card with Edit & Logout CTAs
            if (auth.user != null) ...[
              LikaCard(
                color: AppColors.surfaceMuted,
                onTap: () => _editProfileSheet(auth.user!),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Text(
                        auth.user!.name.isNotEmpty
                            ? auth.user!.name[0].toUpperCase()
                            : 'S',
                        style: AppTypography.label.copyWith(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(auth.user!.name, style: AppTypography.headingSm),
                          Text(
                            '${auth.user!.email} • ${auth.user!.phone}',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                    ),
                    const StatusBadge(label: 'Ubah Profil'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              LikaButton(
                label: 'Keluar dari Akun',
                variant: LikaButtonVariant.destructive,
                icon: LucideIcons.logOut,
                onPressed: _confirmLogout,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.textColor,
  });

  final String label;
  final String value;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(
              color: textColor.withValues(alpha: 0.8),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.headingSm.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
