import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_assets.dart';

class MarketProduct {
  const MarketProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.rating,
    required this.category,
    required this.isPopular,
    required this.isRecommended,
    required this.imageAsset,
    required this.description,
    required this.tasteNotes,
    required this.weightLabel,
    required this.sellerName,
  });

  final String id;
  final String name;
  final int price;
  final double rating;
  final String category;
  final bool isPopular;
  final bool isRecommended;
  final String imageAsset;
  final String description;
  final String tasteNotes;
  final String weightLabel;
  final String sellerName;
}

class CartItem {
  const CartItem({required this.product, required this.quantity});

  final MarketProduct product;
  final int quantity;

  int get subtotal => product.price * quantity;

  CartItem copyWith({int? quantity}) =>
      CartItem(product: product, quantity: quantity ?? this.quantity);
}

class MarketState {
  const MarketState({
    required this.products,
    required this.cart,
    required this.selectedTab,
    required this.searchQuery,
  });

  final List<MarketProduct> products;
  final List<CartItem> cart;
  final String selectedTab;
  final String searchQuery;

  int get totalItems => cart.fold(0, (sum, item) => sum + item.quantity);

  int get totalPrice => cart.fold(0, (sum, item) => sum + item.subtotal);

  List<MarketProduct> get visibleProducts {
    final base = products.where((p) {
      if (selectedTab == 'Popular') return p.isPopular;
      if (selectedTab == 'Recommended') return p.isRecommended;
      return true;
    });
    final q = searchQuery.trim().toLowerCase();
    if (q.isEmpty) return base.toList();
    return base
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.tasteNotes.toLowerCase().contains(q),
        )
        .toList();
  }

  MarketState copyWith({
    List<CartItem>? cart,
    String? selectedTab,
    String? searchQuery,
  }) {
    return MarketState(
      products: products,
      cart: cart ?? this.cart,
      selectedTab: selectedTab ?? this.selectedTab,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

const List<MarketProduct> _seedProducts = [
  MarketProduct(
    id: 'apel-batu',
    name: 'Apel Batu',
    price: 30000,
    rating: 4.5,
    category: 'Buah Segar',
    isPopular: true,
    isRecommended: true,
    imageAsset: AppAssets.marketApel,
    description:
        'Apel segar langsung dari kota Batu, Malang, dikenal dengan rasanya yang manis sedikit asam dan teksturnya yang renyah. Cocok dikonsumsi langsung atau dijadikan jus segar untuk menemani hari-harimu yang aktif.',
    tasteNotes: 'Manis, Segar, Asam',
    weightLabel: '1 kg',
    sellerName: 'Kebun Apel Cak Ka',
  ),
  MarketProduct(
    id: 'sayur-segar',
    name: 'Sayur Segar',
    price: 5000,
    rating: 4.7,
    category: 'Sayuran',
    isPopular: true,
    isRecommended: true,
    imageAsset: AppAssets.marketSayur,
    description:
        'Paket sayuran organik petik pagi dari petani Desa Bumiaji, Kota Batu. Bebas pestisida sintetis dan dikemas rapi agar kesegarannya terjaga sampai di dapur Anda.',
    tasteNotes: 'Renya, Segar, Alami',
    weightLabel: '500 gr',
    sellerName: 'Kebun Cak Bisma',
  ),
  MarketProduct(
    id: 'stroberi-batu',
    name: 'Stroberi Batu',
    price: 50000,
    rating: 4.8,
    category: 'Buah Segar',
    isPopular: true,
    isRecommended: true,
    imageAsset: AppAssets.marketStroberi,
    description:
        'Buah stroberi merah cerah pilihan dari dataran tinggi Batu dengan aroma harum dan rasa manis segar yang pas untuk dessert maupun smoothies.',
    tasteNotes: 'Manis, Juicy, Harum',
    weightLabel: '500 gr',
    sellerName: 'UMKM Stroberi Pandanrejo',
  ),
  MarketProduct(
    id: 'jeruk-madu',
    name: 'Jeruk Madu Malang',
    price: 24000,
    rating: 4.6,
    category: 'Buah Segar',
    isPopular: false,
    isRecommended: true,
    imageAsset: AppAssets.momenJeruk,
    description:
        'Jeruk peras dan konsumsi langsung dengan kadar kemanisan tinggi langsung dari kebun petani Pandanrejo.',
    tasteNotes: 'Manis Madu, Segar',
    weightLabel: '1 kg',
    sellerName: 'Agrowisata Jeruk Madu',
  ),
];

class MarketNotifier extends Notifier<MarketState> {
  @override
  MarketState build() {
    return const MarketState(
      products: _seedProducts,
      cart: [],
      selectedTab: 'Komoditas',
      searchQuery: '',
    );
  }

  void setTab(String tab) {
    state = state.copyWith(selectedTab: tab);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void addToCart(MarketProduct product, {int quantity = 1}) {
    if (quantity <= 0) return;
    final list = List<CartItem>.from(state.cart);
    final idx = list.indexWhere((e) => e.product.id == product.id);
    if (idx >= 0) {
      list[idx] = list[idx].copyWith(quantity: list[idx].quantity + quantity);
    } else {
      list.add(CartItem(product: product, quantity: quantity));
    }
    state = state.copyWith(cart: list);
  }

  void updateCartQuantity(String productId, int quantity) {
    final list = List<CartItem>.from(state.cart);
    final idx = list.indexWhere((e) => e.product.id == productId);
    if (idx < 0) return;
    if (quantity <= 0) {
      list.removeAt(idx);
    } else {
      list[idx] = list[idx].copyWith(quantity: quantity);
    }
    state = state.copyWith(cart: list);
  }

  void clearCart() {
    state = state.copyWith(cart: []);
  }
}

final marketProvider = NotifierProvider<MarketNotifier, MarketState>(
  MarketNotifier.new,
);
