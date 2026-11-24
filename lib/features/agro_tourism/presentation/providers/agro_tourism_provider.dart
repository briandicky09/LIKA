import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/storage/prefs_storage.dart';

class TourReview {
  const TourReview({
    required this.author,
    required this.timeAgo,
    required this.rating,
    required this.comment,
    this.photos = const [],
  });

  final String author;
  final String timeAgo;
  final int rating;
  final String comment;
  final List<String> photos;
}

class TourFaq {
  const TourFaq({required this.question, required this.answer});

  final String question;
  final String answer;
}

class AgroDestination {
  const AgroDestination({
    required this.id,
    required this.name,
    required this.packageTitle,
    required this.category,
    required this.location,
    required this.distanceLabel,
    required this.activityTag,
    required this.badgeLabel,
    required this.isOrganicBadge,
    required this.rating,
    required this.reviewCountLabel,
    required this.price,
    required this.duration,
    required this.minCapacity,
    required this.description,
    required this.imageAsset,
    required this.galleryAssets,
    required this.latitude,
    required this.longitude,
    required this.facilities,
    required this.reviews,
    required this.faqs,
  });

  final String id;
  final String name;
  final String packageTitle;
  final String category;
  final String location;
  final String distanceLabel;
  final String activityTag;
  final String badgeLabel;
  final bool isOrganicBadge;
  final double rating;
  final String reviewCountLabel;
  final int price;
  final String duration;
  final String minCapacity;
  final String description;
  final String imageAsset;
  final List<String> galleryAssets;
  final double latitude;
  final double longitude;
  final List<String> facilities;
  final List<TourReview> reviews;
  final List<TourFaq> faqs;
}

class TourismMoment {
  const TourismMoment({
    required this.id,
    required this.title,
    required this.username,
    required this.imageAsset,
    required this.avatarAsset,
    required this.likes,
    required this.viewsLabel,
    required this.isLiked,
  });

  final String id;
  final String title;
  final String username;
  final String imageAsset;
  final String avatarAsset;
  final int likes;
  final String viewsLabel;
  final bool isLiked;

  TourismMoment copyWith({int? likes, bool? isLiked}) {
    return TourismMoment(
      id: id,
      title: title,
      username: username,
      imageAsset: imageAsset,
      avatarAsset: avatarAsset,
      likes: likes ?? this.likes,
      viewsLabel: viewsLabel,
      isLiked: isLiked ?? this.isLiked,
    );
  }
}

class PromoOffer {
  const PromoOffer({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.code,
    required this.discountPercent,
    required this.claimed,
  });

  final String id;
  final String title;
  final String subtitle;
  final String code;
  final int discountPercent;
  final bool claimed;

  PromoOffer copyWith({bool? claimed}) {
    return PromoOffer(
      id: id,
      title: title,
      subtitle: subtitle,
      code: code,
      discountPercent: discountPercent,
      claimed: claimed ?? this.claimed,
    );
  }
}

class AgroTourismState {
  const AgroTourismState({
    required this.destinations,
    required this.moments,
    required this.promos,
    required this.favoriteIds,
    required this.selectedCategory,
    required this.searchQuery,
  });

  final List<AgroDestination> destinations;
  final List<TourismMoment> moments;
  final List<PromoOffer> promos;
  final Set<String> favoriteIds;
  final String selectedCategory;
  final String searchQuery;

  List<AgroDestination> get filteredDestinations {
    return destinations.where((item) {
      final matchesCat = selectedCategory == 'Semua' || item.category == selectedCategory;
      final q = searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.location.toLowerCase().contains(q) ||
          item.activityTag.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();
  }

  AgroTourismState copyWith({
    List<TourismMoment>? moments,
    List<PromoOffer>? promos,
    Set<String>? favoriteIds,
    String? selectedCategory,
    String? searchQuery,
  }) {
    return AgroTourismState(
      destinations: destinations,
      moments: moments ?? this.moments,
      promos: promos ?? this.promos,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

const List<AgroDestination> _seedDestinations = [
  AgroDestination(
    id: 'kebun-cak-ka',
    name: 'Kebun Apel Cak Ka',
    packageTitle: 'Paket Petik Apel Cak Ka',
    category: 'Petik Apel',
    location: 'Batu, Malang, Jawa Timur',
    distanceLabel: '3.2km - Kota Batu',
    activityTag: 'Petik Hari Ini',
    badgeLabel: 'Sertifikasi Organik',
    isOrganicBadge: true,
    rating: 4.9,
    reviewCountLabel: '1.2k ulasan',
    price: 25000,
    duration: '2-3 Jam',
    minCapacity: 'Min. 2 Orang',
    description:
        'Nikmati pengalaman autentik memetik apel Manalagi langsung dari pohonnya di ketinggian Batu, Malang. Apel Manalagi dikenal dengan rasa manisnya yang khas dan aroma yang harum. Anda akan diajak berkeliling kebun yang asri sambil belajar teknik memetik yang benar agar buah tetap segar.',
    imageAsset: AppAssets.kebunCakka,
    galleryAssets: [
      AppAssets.paketApelHero,
      AppAssets.kebunCakka,
      AppAssets.momenApel,
      AppAssets.donasiOrchard,
    ],
    latitude: -7.8614,
    longitude: 112.5292,
    facilities: [
      'Pemandu Lokal Berpengalaman',
      'Alat Petik & Keranjang Bambu',
      'Hasil Panen 1kg (Bisa dibawa pulang)',
      'Welcome Drink Jus Apel Segar',
    ],
    reviews: [
      TourReview(
        author: 'Budi Santoso',
        timeAgo: '2 hari yang lalu',
        rating: 5,
        comment:
            'Apelnya manis-manis banget! Guide-nya juga ramah banget ngasih tau mana yang udah mateng.',
        photos: [AppAssets.reviewPhoto1, AppAssets.reviewPhoto2],
      ),
      TourReview(
        author: 'Siti Aminah',
        timeAgo: '1 minggu yang lalu',
        rating: 5,
        comment:
            'Seru buat ajak anak-anak. Udaranya sejuk dan kebunnya bersih.',
      ),
    ],
    faqs: [
      TourFaq(
        question: 'Apakah boleh membawa hewan peliharaan?',
        answer:
            'Mohon maaf, demi kenyamanan bersama hewan peliharaan tidak diperkenankan di area kebun.',
      ),
      TourFaq(
        question: 'Jam berapa waktu terbaik untuk berkunjung?',
        answer:
            'Disarankan datang pukul 07.30 - 10.00 WIB saat udara masih sejuk dan embun pagi masih segar.',
      ),
    ],
  ),
  AgroDestination(
    id: 'kebun-cak-bisma',
    name: 'Kebun Cak Bisma',
    packageTitle: 'Paket Wisata Kebun Sayur & Stroberi',
    category: 'Kebun Sayur',
    location: 'Bumiaji, Kota Batu',
    distanceLabel: '1.5km - Bumiaji, Batu',
    activityTag: 'Wisata Edukasi',
    badgeLabel: 'Paling Dicari',
    isOrganicBadge: false,
    rating: 4.8,
    reviewCountLabel: '856 ulasan',
    price: 45000,
    duration: '3 Jam',
    minCapacity: 'Min. 2 Orang',
    description:
        'Belajar budidaya sayuran organik hidroponik dan petik stroberi segar langsung dari bedengan bersama petani berpengalaman di Desa Bumiaji.',
    imageAsset: AppAssets.kebunBisma,
    galleryAssets: [
      AppAssets.kebunBisma,
      AppAssets.marketSayur,
      AppAssets.marketStroberi,
    ],
    latitude: -7.8489,
    longitude: 112.5365,
    facilities: [
      'Workshop Hidroponik Organik',
      'Keranjang Panen Sayur Segar',
      'Spot Foto Greenhouse Estetik',
      'Teh Herbal Hangat Khas Batu',
    ],
    reviews: [
      TourReview(
        author: 'Rina Wijaya',
        timeAgo: '3 hari yang lalu',
        rating: 5,
        comment: 'Anak-anak senang sekali panen stroberi dan belajar menanam selada!',
      ),
    ],
    faqs: [
      TourFaq(
        question: 'Apakah cocok untuk rombongan sekolah?',
        answer:
            'Sangat cocok! Kami menyediakan paket edukasi khusus grup dengan pemandu tambahan.',
      ),
    ],
  ),
  AgroDestination(
    id: 'kebun-jeruk-pandanrejo',
    name: 'Agrowisata Jeruk Madu',
    packageTitle: 'Paket Panen Jeruk Madu Malang',
    category: 'Petik Apel',
    location: 'Pandanrejo, Kota Batu',
    distanceLabel: '4.1km - Pandanrejo',
    activityTag: 'Panen Raya',
    badgeLabel: 'Rekomendasi Digro',
    isOrganicBadge: true,
    rating: 4.7,
    reviewCountLabel: '640 ulasan',
    price: 30000,
    duration: '2 Jam',
    minCapacity: 'Min. 1 Orang',
    description:
        'Nikmati manisnya jeruk madu langsung di bawah lereng Gunung Arjuno dengan panorama persawahan dan udara pegunungan yang jernih.',
    imageAsset: AppAssets.momenJeruk,
    galleryAssets: [
      AppAssets.momenJeruk,
      AppAssets.momenRice,
    ],
    latitude: -7.8781,
    longitude: 112.5484,
    facilities: [
      'Makan Jeruk Sepuasnya di Kebun',
      'Voucher Diskon Pasar Rakyat 10%',
      'Area Parkir Luas & Mushola',
    ],
    reviews: [
      TourReview(
        author: 'Andi Pratama',
        timeAgo: '5 hari yang lalu',
        rating: 5,
        comment: 'Jeruknya manis tanpa biji, pemandangannya keren banget!',
      ),
    ],
    faqs: [
      TourFaq(
        question: 'Apakah tiket termasuk buah yang dibawa pulang?',
        answer:
            'Tiket masuk sudah termasuk makan sepuasnya di kebun, untuk dibawa pulang ditimbang Rp 18.000/kg.',
      ),
    ],
  ),
];

const List<TourismMoment> _seedMoments = [
  TourismMoment(
    id: 'm1',
    title: 'Pagi Syahdu di Kebun Batu',
    username: '@ananda_Ganteng',
    imageAsset: AppAssets.momenApel,
    avatarAsset: AppAssets.avatarAnanda,
    likes: 1200,
    viewsLabel: '8k',
    isLiked: false,
  ),
  TourismMoment(
    id: 'm2',
    title: 'Panen Jeruk Madu Seger Banget!',
    username: '@petani_agro99',
    imageAsset: AppAssets.momenJeruk,
    avatarAsset: AppAssets.avatarPetani,
    likes: 950,
    viewsLabel: '5.4k',
    isLiked: false,
  ),
  TourismMoment(
    id: 'm3',
    title: 'Pesona Terasering Pagi Hari',
    username: '@sobat_malang',
    imageAsset: AppAssets.momenRice,
    avatarAsset: AppAssets.avatarAnanda,
    likes: 780,
    viewsLabel: '4.1k',
    isLiked: false,
  ),
];

const List<PromoOffer> _seedPromos = [
  PromoOffer(
    id: 'p1',
    title: 'Festival Apel & Panen Raya!',
    subtitle: 'Diskon s/d 50% untuk semua hasil bumi.',
    code: 'PANEN50',
    discountPercent: 50,
    claimed: false,
  ),
  PromoOffer(
    id: 'p2',
    title: 'Paket Wisata Keluarga – Hemat 30%',
    subtitle: 'Nikmati akhir pekan seru di kebun pilihan dengan harga spesial.',
    code: 'KELUARGA30',
    discountPercent: 30,
    claimed: false,
  ),
  PromoOffer(
    id: 'p3',
    title: 'Gratis Ongkir Pasar Rakyat',
    subtitle: 'Minimal belanja IDR 50.000 area Malang & Mojokerto.',
    code: 'ONGKIRAGRO',
    discountPercent: 15,
    claimed: false,
  ),
];

class AgroTourismNotifier extends Notifier<AgroTourismState> {
  @override
  AgroTourismState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedFavs = prefs.getStringList(StorageKeys.favoriteIds) ?? [];
    return AgroTourismState(
      destinations: _seedDestinations,
      moments: _seedMoments,
      promos: _seedPromos,
      favoriteIds: savedFavs.toSet(),
      selectedCategory: 'Semua',
      searchQuery: '',
    );
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<void> toggleFavorite(String destinationId) async {
    final next = Set<String>.from(state.favoriteIds);
    if (!next.add(destinationId)) {
      next.remove(destinationId);
    }
    state = state.copyWith(favoriteIds: next);
    await ref
        .read(sharedPreferencesProvider)
        .setStringList(StorageKeys.favoriteIds, next.toList());
  }

  void toggleMomentLike(String momentId) {
    final updated = state.moments.map((m) {
      if (m.id != momentId) return m;
      final liked = !m.isLiked;
      return m.copyWith(isLiked: liked, likes: m.likes + (liked ? 1 : -1));
    }).toList();
    state = state.copyWith(moments: updated);
  }

  void claimPromo(String promoId) {
    final updated = state.promos
        .map((p) => p.id == promoId ? p.copyWith(claimed: true) : p)
        .toList();
    state = state.copyWith(promos: updated);
  }
}

final agroTourismProvider =
    NotifierProvider<AgroTourismNotifier, AgroTourismState>(
  AgroTourismNotifier.new,
);
