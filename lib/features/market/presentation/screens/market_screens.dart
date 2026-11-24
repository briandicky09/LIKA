import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_empty_state.dart';
import '../../../../core/widgets/lika_button.dart';
import '../../../../core/widgets/lika_card.dart';
import '../../../orders/presentation/providers/orders_provider.dart';
import '../providers/market_provider.dart';

/// Pasar Rakyat catalog matching Figma node 4:744 ("Market 1").
class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  static const List<String> _tabs = ['Komoditas', 'Popular', 'Recommended'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    InkWell(
                      onTap: () => context.push(RoutePaths.marketCart),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: const Icon(
                          LucideIcons.shoppingCart,
                          size: 20,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    if (state.totalItems > 0)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.accentOrange,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${state.totalItems}',
                            style: AppTypography.caption.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),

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
                          Container(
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

            // Commodity List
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
                            Text(product.name, style: AppTypography.headingSm),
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

/// Product detail screen matching Figma node 4:950 ("Market 2").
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
    final products = ref.watch(marketProvider).products;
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
                height: 310,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withValues(alpha: 0.9),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                      onPressed: () => context.pop(),
                    ),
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
                            onTap: _qty > 1
                                ? () => setState(() => _qty--)
                                : null,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              '$_qty',
                              style: AppTypography.headingMd,
                            ),
                          ),
                          _QtyButton(
                            icon: Icons.add_rounded,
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
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Total Harga:', style: AppTypography.caption),
                        Text(
                          CurrencyFormatter.formatIdr(total),
                          style: AppTypography.headingMd,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 170,
                    child: LikaButton(
                      label: 'Pesan',
                      borderRadius: 999,
                      onPressed: () {
                        ref
                            .read(marketProvider.notifier)
                            .addToCart(product, quantity: _qty);
                        context.push(RoutePaths.marketCart);
                      },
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

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: onTap == null ? AppColors.borderSubtle : AppColors.inkPrimary,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: onTap == null ? AppColors.inkMuted : AppColors.inkPrimary,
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
  final _addressCtrl = TextEditingController(
    text: 'Apel Cak Ka, Trawas, Mojokerto Jawa Timur',
  );

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final market = ref.watch(marketProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang & Checkout')),
      body: market.cart.isEmpty
          ? AppEmptyState(
              icon: LucideIcons.shoppingBag,
              title: 'Keranjang Masih Kosong',
              subtitle:
                  'Yuk pilih buah dan sayur segar langsung dari petani Batu & Malang.',
              action: LikaButton(
                label: 'Jelajahi Pasar Rakyat',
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
                            onPressed: () => ref
                                .read(marketProvider.notifier)
                                .updateCartQuantity(
                                  item.product.id,
                                  item.quantity - 1,
                                ),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('${item.quantity}', style: AppTypography.label),
                          IconButton(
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
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Metode Pembayaran', style: AppTypography.headingSm),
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Pembayaran', style: AppTypography.bodyMd),
                      Text(
                        CurrencyFormatter.formatRp(market.totalPrice),
                        style: AppTypography.headingMd.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                LikaButton(
                  label: 'Konfirmasi & Bayar',
                  onPressed: () {
                    final first = market.cart.first;
                    final resi =
                        '0112${DateTime.now().millisecondsSinceEpoch.toString().substring(1)}';
                    ref.read(ordersProvider.notifier).addOrder(
                          LikaOrder(
                            resiCode: resi,
                            title: market.cart.length > 1
                                ? '${first.product.name} +${market.cart.length - 1} lainnya'
                                : first.product.name,
                            category: 'Pasar Rakyat',
                            recipientName: 'Cak Ka',
                            recipientRole: 'Pembeli',
                            destinationAddress: _addressCtrl.text.trim(),
                            originLabel: first.product.sellerName,
                            driverStatus: 'Driver sedang menjemput paket',
                            etaLabel: 'Est: Hari ini, 16:00 WIB',
                            totalPrice: market.totalPrice,
                            weightLabel: '${market.totalItems} pack',
                            imageAsset: first.product.imageAsset,
                            status: OrderStatus.inTransit,
                            progress: 0.35,
                            paymentMethod: _paymentMethod,
                          ),
                        );
                    ref.read(marketProvider.notifier).clearCart();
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
              Container(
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
              const SizedBox(height: 24),
              Text(
                'Pesanan Sedang Diproses!',
                style: AppTypography.headingLg,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'Petani mitra kami sedang menyiapkan hasil bumi segarmu. Kamu bisa melacak perjalanan kurir secara langsung.',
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
