import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/storage/prefs_storage.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../agro_tourism/presentation/providers/agro_tourism_provider.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';
import '../../../orders/presentation/providers/orders_provider.dart';
import '../providers/market_provider.dart';

/// Pasar Rakyat catalog matching Figma node 4:744 ("Market 1") with search & live cart.
class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  static const List<String> _tabs = ['Komoditas', 'Popular', 'Recommended'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(marketProvider);
    final visible = state.visibleProducts;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 108),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pasar Rakyat', style: AppTypography.displaySm),
                      const SizedBox(height: 4),
                      Text(
                        'Jelajahi Aneka Komoditas\nUnggulan Kami!',
                        style: AppTypography.bodySm,
                      ),
                    ],
                  ),
                ),
                LikaIconButton(
                  icon: LucideIcons.shoppingCart,
                  tooltip: 'Buka Keranjang',
                  iconColor: AppColors.primary,
                  badgeCount: state.totalItems,
                  onPressed: () => context.push(RoutePaths.marketCart),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Search Product Field
            TextField(
              controller: _searchCtrl,
              onChanged: (v) =>
                  ref.read(marketProvider.notifier).setSearchQuery(v),
              decoration: InputDecoration(
                hintText: 'Cari apel, sayur, stroberi, atau rasa...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: state.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref.read(marketProvider.notifier).setSearchQuery('');
                        },
                      ),
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: AppColors.borderSubtle),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: AppColors.borderSubtle),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Featured Horizontal Cards
            SizedBox(
              height: 214,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: state.products.take(3).length,
                separatorBuilder: (context, index) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final product = state.products[index];
                  return SizedBox(
                    width: 192,
                    child: LikaCard(
                      padding: EdgeInsets.zero,
                      onTap: () => context.push(
                        RoutePaths.productDetailPath(product.id),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                            child: Image.asset(
                              product.imageAsset,
                              height: 132,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.headingSm,
                                ),
                                const SizedBox(height: 6),
                                _StarRow(rating: product.rating),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 22),

            // Category Underline Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _tabs.map((tab) {
                  final selected = state.selectedTab == tab;
                  return Padding(
                    padding: const EdgeInsets.only(right: 22),
                    child: GestureDetector(
                      onTap: () => ref.read(marketProvider.notifier).setTab(tab),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tab,
                            style: AppTypography.headingSm.copyWith(
                              fontSize: 15,
                              color: selected
                                  ? AppColors.inkPrimary
                                  : AppColors.inkMuted,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            height: 3,
                            width: 44,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.inkPrimary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            if (visible.isEmpty)
              AppEmptyState(
                icon: LucideIcons.packageSearch,
                title: 'Produk Tidak Ditemukan',
                subtitle: 'Coba ubah kata kunci atau pilih tab Komoditas.',
                action: LikaButton(
                  label: 'Reset Pencarian',
                  isFullWidth: false,
                  size: LikaButtonSize.compact,
                  onPressed: () {
                    _searchCtrl.clear();
                    ref.read(marketProvider.notifier).setSearchQuery('');
                    ref.read(marketProvider.notifier).setTab('Komoditas');
                  },
                ),
              )
            else
              ...visible.map(
                (product) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: LikaCard(
                    padding: const EdgeInsets.all(12),
                    onTap: () =>
                        context.push(RoutePaths.productDetailPath(product.id)),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            product.imageAsset,
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product.name,
                                style: AppTypography.headingSm,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                CurrencyFormatter.formatIdr(product.price),
                                style: AppTypography.bodySm.copyWith(
                                  color: AppColors.inkSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _StarRow(rating: product.rating),
                      ],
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

class _StarRow extends StatelessWidget {
  const _StarRow({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final full = rating.floor();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(
          5,
          (i) => Icon(
            Icons.star_rounded,
            size: 14,
            color: i < full ? AppColors.accentAmber : const Color(0xFFD6DBD8),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          rating.toStringAsFixed(1),
          style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// Product detail screen matching Figma node 4:950 ("Market 2") with accessible stepper & dual CTAs.
class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final market = ref.watch(marketProvider);
    final products = market.products;
    final product = products.firstWhere(
      (p) => p.id == widget.productId,
      orElse: () => products.first,
    );
    final total = product.price * _qty;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          Stack(
            children: [
              Image.asset(
                product.imageAsset,
                height: 290,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      LikaIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        tooltip: 'Kembali',
                        onPressed: () => context.pop(),
                      ),
                      LikaIconButton(
                        icon: LucideIcons.shoppingCart,
                        tooltip: 'Buka Keranjang',
                        iconColor: AppColors.primary,
                        badgeCount: market.totalItems,
                        onPressed: () => context.push(RoutePaths.marketCart),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              transform: Matrix4.translationValues(0, -24, 0),
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: ListView(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.name, style: AppTypography.headingLg),
                            const SizedBox(height: 6),
                            _StarRow(rating: product.rating),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          _QtyButton(
                            icon: Icons.remove_rounded,
                            tooltip: 'Kurangi jumlah',
                            onTap: _qty > 1
                                ? () => setState(() => _qty--)
                                : null,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              '$_qty',
                              style: AppTypography.headingMd,
                            ),
                          ),
                          _QtyButton(
                            icon: Icons.add_rounded,
                            tooltip: 'Tambah jumlah',
                            onTap: () => setState(() => _qty++),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    product.description,
                    style: AppTypography.bodySm.copyWith(height: 1.55),
                  ),
                  const SizedBox(height: 18),
                  Text('Rasa :', style: AppTypography.label),
                  const SizedBox(height: 4),
                  Text(product.tasteNotes, style: AppTypography.bodySm),
                  const SizedBox(height: 12),
                  Text(
                    'Asal Kebun: ${product.sellerName} (${product.weightLabel}/pack)',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Harga:', style: AppTypography.bodySm),
                      Text(
                        CurrencyFormatter.formatIdr(total),
                        style: AppTypography.headingMd.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: LikaButton(
                          label: '+ Keranjang',
                          variant: LikaButtonVariant.secondary,
                          isPill: true,
                          onPressed: () async {
                            await ref
                                .read(marketProvider.notifier)
                                .addToCart(product, quantity: _qty);
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '$_qty ${product.name} ditambahkan ke keranjang.',
                                ),
                                action: SnackBarAction(
                                  label: 'Lihat',
                                  onPressed: () =>
                                      context.push(RoutePaths.marketCart),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LikaButton(
                          label: 'Pesan Sekarang',
                          isPill: true,
                          onPressed: () async {
                            await ref
                                .read(marketProvider.notifier)
                                .addToCart(product, quantity: _qty);
                            if (!context.mounted) return;
                            context.push(RoutePaths.marketCart);
                          },
                        ),
                      ),
                    ],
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

class _QtyButton extends StatelessWidget {
  const _QtyButton({
    required this.icon,
    required this.tooltip,
    this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: onTap == null
                    ? AppColors.borderSubtle
                    : AppColors.inkPrimary,
              ),
            ),
            child: Icon(
              icon,
              size: 16,
              color: onTap == null ? AppColors.inkMuted : AppColors.inkPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Market Cart & Checkout screen covering Figma Market 3-14 checkout flow.
class MarketCartScreen extends ConsumerStatefulWidget {
  const MarketCartScreen({super.key});

  @override
  ConsumerState<MarketCartScreen> createState() => _MarketCartScreenState();
}

class _MarketCartScreenState extends ConsumerState<MarketCartScreen> {
  String _paymentMethod = 'QRIS';
  String? _selectedPromoId;
  late final TextEditingController _addressCtrl;

  @override
  void initState() {
    super.initState();
    final savedAddr = ref
        .read(sharedPreferencesProvider)
        .getString(StorageKeys.deliveryAddress);
    _addressCtrl = TextEditingController(
      text: savedAddr ?? 'Apel Cak Ka, Trawas, Mojokerto Jawa Timur',
    );
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmRemove(CartItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Produk?'),
        content: Text(
          'Hapus ${item.product.name} dari keranjang belanja kamu?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Hapus',
              style: TextStyle(color: AppColors.dangerText),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(marketProvider.notifier).removeItem(item.product.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final market = ref.watch(marketProvider);
    final claimedPromos = ref.watch(agroTourismProvider).claimedPromos;
    final appliedPromo = _selectedPromoId == null
        ? null
        : claimedPromos
            .where((p) => p.id == _selectedPromoId)
            .cast<PromoOffer?>()
            .firstOrNull;
    final discount = appliedPromo == null
        ? 0
        : (market.totalPrice * appliedPromo.discountPercent ~/ 100);
    final grandTotal = (market.totalPrice - discount).clamp(0, market.totalPrice);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang & Checkout'),
        actions: [
          if (market.cart.isNotEmpty)
            IconButton(
              tooltip: 'Kosongkan keranjang',
              icon: const Icon(
                LucideIcons.trash2,
                color: AppColors.dangerText,
              ),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Kosongkan Keranjang?'),
                    content: const Text(
                      'Semua produk di keranjang akan dihapus.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text('Batal'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: Text(
                          'Kosongkan',
                          style: TextStyle(color: AppColors.dangerText),
                        ),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await ref.read(marketProvider.notifier).clearCart();
                }
              },
            ),
        ],
      ),
      body: market.cart.isEmpty
          ? AppEmptyState(
              icon: LucideIcons.shoppingBag,
              title: 'Keranjang Masih Kosong',
              subtitle:
                  'Yuk pilih buah dan sayur segar langsung dari petani Batu & Malang.',
              action: LikaButton(
                label: 'Jelajahi Pasar Rakyat',
                isFullWidth: false,
                onPressed: () => context.go(RoutePaths.pasar),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...market.cart.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LikaCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              item.product.imageAsset,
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
                                  item.product.name,
                                  style: AppTypography.headingSm,
                                ),
                                Text(
                                  CurrencyFormatter.formatIdr(item.subtotal),
                                  style: AppTypography.label.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Kurangi',
                            onPressed: () {
                              if (item.quantity <= 1) {
                                _confirmRemove(item);
                              } else {
                                ref
                                    .read(marketProvider.notifier)
                                    .updateCartQuantity(
                                      item.product.id,
                                      item.quantity - 1,
                                    );
                              }
                            },
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('${item.quantity}', style: AppTypography.label),
                          IconButton(
                            tooltip: 'Tambah',
                            onPressed: () => ref
                                .read(marketProvider.notifier)
                                .updateCartQuantity(
                                  item.product.id,
                                  item.quantity + 1,
                                ),
                            icon: const Icon(
                              Icons.add_circle_outline,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Alamat Pengiriman', style: AppTypography.headingSm),
                const SizedBox(height: 8),
                TextField(
                  controller: _addressCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Masukkan alamat pengiriman lengkap...',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                if (claimedPromos.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Voucher Diklaim', style: AppTypography.headingSm),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: claimedPromos
                        .map(
                          (p) => ChoiceChip(
                            label: Text('${p.code} (-${p.discountPercent}%)'),
                            selected: _selectedPromoId == p.id,
                            onSelected: (v) => setState(
                              () => _selectedPromoId = v ? p.id : null,
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  'Metode Pembayaran (Simulasi Offline)',
                  style: AppTypography.headingSm,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ['QRIS', 'E-wallet', 'Transfer Bank']
                      .map(
                        (m) => ChoiceChip(
                          label: Text(m),
                          selected: _paymentMethod == m,
                          onSelected: (_) =>
                              setState(() => _paymentMethod = m),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 18),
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
                              CurrencyFormatter.formatRp(market.totalPrice),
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
                        const Divider(height: 14),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Pembayaran', style: AppTypography.bodyMd),
                          Text(
                            CurrencyFormatter.formatRp(grandTotal),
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
                  label: 'Konfirmasi & Buat Pesanan',
                  onPressed: () async {
                    final address = _addressCtrl.text.trim();
                    if (address.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Alamat pengiriman wajib diisi sebelum checkout.',
                          ),
                        ),
                      );
                      return;
                    }
                    await ref
                        .read(sharedPreferencesProvider)
                        .setString(StorageKeys.deliveryAddress, address);

                    final first = market.cart.first;
                    final userName =
                        ref.read(authSessionProvider).user?.name ?? 'Sobat Agro';
                    final resi =
                        '0112${DateTime.now().millisecondsSinceEpoch.toString().substring(1)}';
                    await ref.read(ordersProvider.notifier).addOrder(
                          LikaOrder(
                            resiCode: resi,
                            title: market.cart.length > 1
                                ? '${first.product.name} +${market.cart.length - 1} lainnya'
                                : first.product.name,
                            category: 'Pasar Rakyat',
                            recipientName: userName,
                            recipientRole: 'Pembeli',
                            destinationAddress: address,
                            originLabel: first.product.sellerName,
                            driverStatus:
                                'Simulasi pengiriman: Pesanan sedang disiapkan',
                            etaLabel: 'Estimasi offline: ±1 hari',
                            totalPrice: grandTotal,
                            weightLabel: '${market.totalItems} pack',
                            imageAsset: first.product.imageAsset,
                            status: OrderStatus.inTransit,
                            progress: 0.35,
                            paymentMethod: '$_paymentMethod (Simulasi Offline)',
                          ),
                        );
                    await ref.read(marketProvider.notifier).clearCart();
                    if (!context.mounted) return;
                    context.go(RoutePaths.marketSuccess);
                  },
                ),
              ],
            ),
    );
  }
}

/// Market checkout success screen.
class MarketSuccessScreen extends StatelessWidget {
  const MarketSuccessScreen({super.key});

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
                    Icons.local_shipping_rounded,
                    size: 48,
                    color: AppColors.primaryBright,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Pesanan Lokal Dibuat!',
                style: AppTypography.headingLg,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Pesanan simulasi offline sudah tercatat di menu Pesanan. Kamu bisa membuka tampilan pelacakan pengiriman kapan saja.',
                style: AppTypography.bodySm,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              LikaButton(
                label: 'Lacak Pesanan',
                onPressed: () => context.go(RoutePaths.pesanan),
              ),
              const SizedBox(height: 12),
              LikaButton(
                label: 'Belanja Lagi',
                variant: LikaButtonVariant.outline,
                onPressed: () => context.go(RoutePaths.pasar),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
