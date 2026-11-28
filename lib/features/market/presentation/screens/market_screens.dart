import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_motion.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/storage/prefs_storage.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../../core/widgets/lika_image.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../agro_tourism/presentation/providers/agro_tourism_provider.dart';
import '../../../authentication/presentation/providers/auth_session_provider.dart';
import '../../../orders/presentation/providers/orders_provider.dart';
import '../providers/market_provider.dart';

/// Mobile-first Pasar Rakyat catalog with AppBar, live cart badge,
/// featured strip, quick add-to-cart button, and clean commodity cards.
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

  Future<void> _quickAdd(MarketProduct product) async {
    await ref.read(marketProvider.notifier).addToCart(product, quantity: 1);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('1 ${product.name} ditambahkan ke keranjang.'),
        action: SnackBarAction(
          label: 'Lihat',
          onPressed: () => context.push(RoutePaths.marketCart),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(marketProvider);
    final visible = state.visibleProducts;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        centerTitle: false,
        title: const Text('Pasar Rakyat'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: LikaIconButton(
              icon: LucideIcons.shoppingCart,
              tooltip: 'Buka Keranjang',
              badgeCount: state.totalItems,
              onPressed: () => context.push(RoutePaths.marketCart),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(vertical: 14),
        children: [
          ResponsiveContent(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Panen segar langsung dari petani Kota Batu & Malang',
                  style: AppTypography.bodySm,
                ),
                const SizedBox(height: 12),

                // Search Field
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
                              ref
                                  .read(marketProvider.notifier)
                                  .setSearchQuery('');
                            },
                          ),
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: AppRadii.pillRadius,
                      borderSide:
                          const BorderSide(color: AppColors.borderSubtle),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: AppRadii.pillRadius,
                      borderSide:
                          const BorderSide(color: AppColors.borderSubtle),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Featured Horizontal Cards
                SizedBox(
                  height: 204,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: state.products.take(3).length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final product = state.products[index];
                      return SizedBox(
                        width: 184,
                        child: LikaCard(
                          padding: EdgeInsets.zero,
                          onTap: () => context.push(
                            RoutePaths.productDetailPath(product.id),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LikaAssetImage(
                                asset: product.imageAsset,
                                height: 112,
                                width: double.infinity,
                                borderRadius: 16,
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.headingSm.copyWith(
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      CurrencyFormatter.formatIdr(
                                          product.price),
                                      style: AppTypography.label.copyWith(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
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
                const SizedBox(height: 18),

                // Pill Category Tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _tabs.map((tab) {
                      final selected = state.selectedTab == tab;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(tab),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          labelStyle: AppTypography.label.copyWith(
                            color:
                                selected ? Colors.white : AppColors.inkPrimary,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadii.pillRadius,
                            side: BorderSide(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.borderSubtle,
                            ),
                          ),
                          onSelected: (_) =>
                              ref.read(marketProvider.notifier).setTab(tab),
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
                        onTap: () => context.push(
                          RoutePaths.productDetailPath(product.id),
                        ),
                        child: Row(
                          children: [
                            LikaAssetImage(
                              asset: product.imageAsset,
                              width: 72,
                              height: 72,
                              borderRadius: 14,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.headingSm,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${product.sellerName} • ${product.weightLabel}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.caption,
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        CurrencyFormatter.formatIdr(
                                          product.price,
                                        ),
                                        style: AppTypography.label.copyWith(
                                          color: AppColors.primary,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                      _StarRow(rating: product.rating),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            LikaIconButton(
                              icon: Icons.add_rounded,
                              tooltip: 'Tambah ${product.name} ke keranjang',
                              style: LikaIconButtonStyle.tinted,
                              iconColor: AppColors.primary,
                              onPressed: () => _quickAdd(product),
                            ),
                          ],
                        ),
                      ),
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
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// Mobile-first Product Detail using CustomScrollView + SliverAppBar
/// (removes brittle Matrix4 negative offset hack) and sticky bottom checkout bar.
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
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 260,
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
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
                child: LikaIconButton(
                  icon: LucideIcons.shoppingCart,
                  tooltip: 'Buka Keranjang',
                  style: LikaIconButtonStyle.translucent,
                  iconColor: AppColors.primary,
                  badgeCount: market.totalItems,
                  onPressed: () => context.push(RoutePaths.marketCart),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Image.asset(
                product.imageAsset,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ResponsiveContent(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const StatusBadge(
                              label: 'PANEN LOKAL',
                              backgroundColor: AppColors.tileGreenBg,
                              textColor: AppColors.primary,
                            ),
                            const SizedBox(height: 8),
                            Text(product.name, style: AppTypography.headingLg),
                            const SizedBox(height: 6),
                            _StarRow(rating: product.rating),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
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
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text('$_qty', style: AppTypography.headingMd),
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
                  const SizedBox(height: 12),
                  Text(
                    '${CurrencyFormatter.formatIdr(product.price)} / ${product.weightLabel}',
                    style: AppTypography.headingMd.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    product.description,
                    style: AppTypography.bodySm.copyWith(height: 1.55),
                  ),
                  const SizedBox(height: 16),
                  LikaCard(
                    color: AppColors.surfaceMuted,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Catatan Rasa', style: AppTypography.label),
                        const SizedBox(height: 4),
                        Text(product.tasteNotes, style: AppTypography.bodySm),
                        const SizedBox(height: 10),
                        Text('Asal Kebun', style: AppTypography.label),
                        const SizedBox(height: 4),
                        Text(
                          '${product.sellerName} (${product.weightLabel}/pack)',
                          style: AppTypography.bodySm,
                        ),
                      ],
                    ),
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
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxContentWidth,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Total Harga ($_qty pack):',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm,
                      ),
                    ),
                    const SizedBox(width: 8),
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
          width: 48,
          height: 48,
          alignment: Alignment.center,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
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

/// Market Cart & Checkout screen with AppDialog confirmation.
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
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Hapus Produk?',
      message: 'Hapus ${item.product.name} dari keranjang belanja kamu?',
      confirmLabel: 'Hapus',
      isDestructive: true,
      icon: LucideIcons.trash2,
    );
    if (confirmed) {
      await ref.read(marketProvider.notifier).removeItem(item.product.id);
    }
  }

  Future<void> _confirmClearCart() async {
    final ok = await AppDialog.confirm(
      context,
      title: 'Kosongkan Keranjang?',
      message: 'Semua produk di keranjang akan dihapus.',
      confirmLabel: 'Kosongkan',
      isDestructive: true,
      icon: LucideIcons.trash2,
    );
    if (ok) {
      await ref.read(marketProvider.notifier).clearCart();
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
              onPressed: _confirmClearCart,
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
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(vertical: 16),
              children: [
                ResponsiveContent(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...market.cart.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: LikaCard(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                LikaAssetImage(
                                  asset: item.product.imageAsset,
                                  width: 60,
                                  height: 60,
                                  borderRadius: 12,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.product.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.headingSm,
                                      ),
                                      Text(
                                        CurrencyFormatter.formatIdr(
                                          item.subtotal,
                                        ),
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
                                Text(
                                  '${item.quantity}',
                                  style: AppTypography.label,
                                ),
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
                          runSpacing: 6,
                          children: claimedPromos
                              .map(
                                (p) => ChoiceChip(
                                  label:
                                      Text('${p.code} (-${p.discountPercent}%)'),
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
                        runSpacing: 6,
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Subtotal',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.bodySm,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    CurrencyFormatter.formatRp(
                                      market.totalPrice,
                                    ),
                                    style: AppTypography.bodySm,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Diskon Voucher',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.bodySm.copyWith(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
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
                      SafeArea(
                        top: false,
                        child: LikaButton(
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
                                .setString(
                                    StorageKeys.deliveryAddress, address);

                            final first = market.cart.first;
                            final userName =
                                ref.read(authSessionProvider).user?.name ??
                                    'Sobat Agro';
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
                                    paymentMethod:
                                        '$_paymentMethod (Simulasi Offline)',
                                  ),
                                );
                            await ref.read(marketProvider.notifier).clearCart();
                            if (!context.mounted) return;
                            context.go(RoutePaths.marketSuccess);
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

/// Market checkout success screen.
class MarketSuccessScreen extends StatelessWidget {
  const MarketSuccessScreen({super.key});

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
        Icons.local_shipping_rounded,
        size: 48,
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
