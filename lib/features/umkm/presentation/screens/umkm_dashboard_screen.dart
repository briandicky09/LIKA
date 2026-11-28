import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/storage/prefs_storage.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/lika_image.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';
import '../../../games/presentation/providers/games_provider.dart';
import '../../../orders/presentation/providers/orders_provider.dart';

/// Mobile-first Bisnis / UMKM & Account screen replacing cramped desktop KPI grid
/// with clean partner header, horizontal KPI strip, quick actions, and Settings menu.
class UmkmDashboardScreen extends ConsumerStatefulWidget {
  const UmkmDashboardScreen({super.key});

  @override
  ConsumerState<UmkmDashboardScreen> createState() =>
      _UmkmDashboardScreenState();
}

class _UmkmDashboardScreenState extends ConsumerState<UmkmDashboardScreen> {
  Future<void> _editDeliveryAddress(String currentAddress) async {
    final ctrl = TextEditingController(text: currentAddress);
    await AppBottomSheet.show<void>(
      context,
      title: 'Ubah Alamat Pengiriman',
      subtitle: 'Disimpan secara lokal untuk checkout Pasar Rakyat',
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: ctrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Alamat Lengkap',
              hintText: 'Contoh: Jl. Ijen No. 12, Malang',
            ),
          ),
          const SizedBox(height: 16),
          LikaButton(
            label: 'Simpan Alamat',
            onPressed: () async {
              final saved = ctrl.text.trim();
              if (saved.isNotEmpty) {
                await ref
                    .read(sharedPreferencesProvider)
                    .setString(StorageKeys.deliveryAddress, saved);
                if (mounted) setState(() {});
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _editProfileSheet(AuthUser user) async {
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    await AppBottomSheet.show<void>(
      context,
      title: 'Ubah Profil Akun Demo',
      subtitle: user.email,
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
    );
  }

  Future<void> _confirmLogout() async {
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Keluar dari Akun?',
      message:
          'Sesi login demo akan ditutup dan kamu akan kembali ke halaman Welcome.',
      confirmLabel: 'Keluar',
      isDestructive: true,
      icon: LucideIcons.logOut,
    );
    if (!confirmed) return;
    await ref.read(authSessionProvider.notifier).signOut();
    if (mounted) context.go(RoutePaths.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final auth = ref.watch(authSessionProvider);
    final game = ref.watch(gamesProvider);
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
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        centerTitle: false,
        title: const Text('Umkm Dashboard'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: LikaIconButton(
              icon: LucideIcons.logOut,
              tooltip: 'Keluar Akun',
              style: LikaIconButtonStyle.destructive,
              onPressed: _confirmLogout,
            ),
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
                // Partner Profile Header Card
                LikaCard(
                  onTap: auth.user == null
                      ? null
                      : () => _editProfileSheet(auth.user!),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 26,
                        backgroundImage: AssetImage(AppAssets.avatarPetani),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              auth.user?.name ?? 'Mitra UMKM Kusuma Agro',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.headingSm,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              auth.user != null
                                  ? '${auth.user!.email} • ${auth.user!.phone}'
                                  : 'Mitra Desa Bumiaji, Kota Batu',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption,
                            ),
                            const SizedBox(height: 6),
                            const StatusBadge(
                              label: 'Mode Offline Lokal',
                              backgroundColor: AppColors.tileGreenBg,
                              textColor: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.edit_outlined, size: 18),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Horizontal Mobile KPI Strip
                SizedBox(
                  height: 82,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _StatChipCard(
                        label: 'Nilai Transaksi',
                        value: CurrencyFormatter.formatRp(totalRevenue),
                        color: AppColors.tileGreenBg,
                        textColor: AppColors.primary,
                      ),
                      const SizedBox(width: 10),
                      _StatChipCard(
                        label: 'Total Pesanan',
                        value: '${orders.length} Pesanan',
                        color: AppColors.tileMintBg,
                        textColor: const Color(0xFF047857),
                      ),
                      const SizedBox(width: 10),
                      _StatChipCard(
                        label: 'Dalam Proses',
                        value: '$inProgressCount Aktif',
                        color: AppColors.warningBg,
                        textColor: AppColors.warningText,
                      ),
                      const SizedBox(width: 10),
                      _StatChipCard(
                        label: 'Selesai',
                        value: '$completedCount Tiba',
                        color: AppColors.tileOrangeBg,
                        textColor: AppColors.accentBrown,
                      ),
                      const SizedBox(width: 10),
                      _StatChipCard(
                        label: 'Poin Kebun',
                        value: '${game.xp} XP',
                        color: AppColors.tileSkyBg,
                        textColor: const Color(0xFF0369A1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Proportional Action Row (Balanced 2-column actions)
                Row(
                  children: [
                    Expanded(
                      child: LikaButton(
                        label: 'Pesanan Baru',
                        icon: LucideIcons.shoppingCart,
                        variant: LikaButtonVariant.primarySolid,
                        onPressed: () => context.go(RoutePaths.pasar),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: LikaButton(
                        label: 'Lacak Pesanan',
                        icon: LucideIcons.mapPin,
                        variant: LikaButtonVariant.secondary,
                        onPressed: () => context.push(
                          RoutePaths.orderTrackingPath(currentOrder.resiCode),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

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
                      label: 'Lihat Semua',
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
                          LikaAssetImage(
                            asset: currentOrder.imageAsset,
                            width: 56,
                            height: 56,
                            borderRadius: 12,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'RESI: ${currentOrder.resiCode}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption.copyWith(
                                    color: AppColors.accentBrown,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  currentOrder.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.headingSm,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(
                            label: currentOrder.statusLabel,
                            backgroundColor:
                                currentOrder.status == OrderStatus.completed
                                    ? AppColors.successBg
                                    : AppColors.warningBg,
                            textColor:
                                currentOrder.status == OrderStatus.completed
                                    ? AppColors.successText
                                    : AppColors.warningText,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: AppRadii.pillRadius,
                        child: LinearProgressIndicator(
                          value: currentOrder.progress,
                          minHeight: 6,
                          backgroundColor: AppColors.surfaceMuted,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primaryBright,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Dari: ${currentOrder.originLabel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption,
                            ),
                          ),
                          Text(
                            currentOrder.etaLabel,
                            style: AppTypography.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Structured Pengaturan & Akun Section
                Text('Pengaturan & Akun', style: AppTypography.headingMd),
                const SizedBox(height: 8),
                LikaCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          'Alamat Pengiriman',
                          style: AppTypography.label,
                        ),
                        subtitle: Text(
                          deliveryAddr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _editDeliveryAddress(deliveryAddr),
                      ),
                      if (auth.user != null) ...[
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(
                            LucideIcons.userCog,
                            color: AppColors.primary,
                          ),
                          title: Text(
                            'Ubah Profil Demo',
                            style: AppTypography.label,
                          ),
                          subtitle: Text(
                            '${auth.user!.name} • ${auth.user!.phone}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption,
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => _editProfileSheet(auth.user!),
                        ),
                      ],
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          LucideIcons.shoppingBag,
                          color: AppColors.primary,
                        ),
                        title: Text(
                          'Keranjang Pasar Rakyat',
                          style: AppTypography.label,
                        ),
                        subtitle: Text(
                          'Kelola produk & checkout lokal',
                          style: AppTypography.caption,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(RoutePaths.marketCart),
                      ),
                    ],
                  ),
                ),
                if (auth.user != null) ...[
                  const SizedBox(height: 14),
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
        ],
      ),
    );
  }
}

class _StatChipCard extends StatelessWidget {
  const _StatChipCard({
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
      constraints: const BoxConstraints(minWidth: 132),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
              color: textColor.withValues(alpha: 0.85),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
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
