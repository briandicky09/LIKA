import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_assets.dart';

enum OrderStatus { inTransit, confirmed, completed }

class LikaOrder {
  const LikaOrder({
    required this.resiCode,
    required this.title,
    required this.category,
    required this.recipientName,
    required this.recipientRole,
    required this.destinationAddress,
    required this.originLabel,
    required this.driverStatus,
    required this.etaLabel,
    required this.totalPrice,
    required this.weightLabel,
    required this.imageAsset,
    required this.status,
    required this.progress,
    required this.paymentMethod,
  });

  final String resiCode;
  final String title;
  final String category;
  final String recipientName;
  final String recipientRole;
  final String destinationAddress;
  final String originLabel;
  final String driverStatus;
  final String etaLabel;
  final int totalPrice;
  final String weightLabel;
  final String imageAsset;
  final OrderStatus status;
  final double progress;
  final String paymentMethod;

  String get statusLabel {
    switch (status) {
      case OrderStatus.inTransit:
        return 'Sedang Dikirim';
      case OrderStatus.confirmed:
        return 'Dipesan';
      case OrderStatus.completed:
        return 'Selesai';
    }
  }

  LikaOrder copyWith({
    OrderStatus? status,
    double? progress,
    String? driverStatus,
    String? etaLabel,
  }) {
    return LikaOrder(
      resiCode: resiCode,
      title: title,
      category: category,
      recipientName: recipientName,
      recipientRole: recipientRole,
      destinationAddress: destinationAddress,
      originLabel: originLabel,
      driverStatus: driverStatus ?? this.driverStatus,
      etaLabel: etaLabel ?? this.etaLabel,
      totalPrice: totalPrice,
      weightLabel: weightLabel,
      imageAsset: imageAsset,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      paymentMethod: paymentMethod,
    );
  }
}

const List<LikaOrder> _seedOrders = [
  LikaOrder(
    resiCode: '0112345678901234',
    title: 'Apel Batu',
    category: 'Pasar Rakyat',
    recipientName: 'Cak Ka',
    recipientRole: 'Pembeli',
    destinationAddress: 'Apel Cak Ka, Trawas, Mojokerto Jawa Timur',
    originLabel: 'Kebun Apel Manalagi, Batu Malang',
    driverStatus: 'Driver sudah di Jl. Ijen',
    etaLabel: 'Est: Hari ini, 16:00 WIB',
    totalPrice: 30000,
    weightLabel: '10 kg',
    imageAsset: AppAssets.marketApel,
    status: OrderStatus.inTransit,
    progress: 0.65,
    paymentMethod: 'QRIS',
  ),
  LikaOrder(
    resiCode: 'LIKA-TOUR-202611',
    title: 'Paket Petik Apel Cak Ka',
    category: 'Agro Tourism',
    recipientName: 'Sobat Agro',
    recipientRole: 'Pengunjung (2 Orang)',
    destinationAddress: 'Kebun Apel Cak Ka, Batu, Malang',
    originLabel: 'E-Ticket Agrowisata LIKA',
    driverStatus: 'Jadwal kunjungan terkonfirmasi',
    etaLabel: 'Besok, 08:30 WIB',
    totalPrice: 50000,
    weightLabel: '2 Tiket',
    imageAsset: AppAssets.kebunCakka,
    status: OrderStatus.confirmed,
    progress: 1.0,
    paymentMethod: 'E-wallet',
  ),
];

class OrdersNotifier extends Notifier<List<LikaOrder>> {
  @override
  List<LikaOrder> build() => _seedOrders;

  void addOrder(LikaOrder order) {
    state = [order, ...state];
  }

  void confirmReceipt(String resiCode) {
    state = state.map((o) {
      if (o.resiCode != resiCode) return o;
      return o.copyWith(
        status: OrderStatus.completed,
        progress: 1.0,
        driverStatus: 'Pesanan telah diterima pembeli',
        etaLabel: 'Selesai',
      );
    }).toList();
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<LikaOrder>>(
  OrdersNotifier.new,
);
