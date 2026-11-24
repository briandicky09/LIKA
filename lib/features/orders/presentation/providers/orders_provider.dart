import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/storage/prefs_storage.dart';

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

  Map<String, dynamic> toJson() => {
        'resiCode': resiCode,
        'title': title,
        'category': category,
        'recipientName': recipientName,
        'recipientRole': recipientRole,
        'destinationAddress': destinationAddress,
        'originLabel': originLabel,
        'driverStatus': driverStatus,
        'etaLabel': etaLabel,
        'totalPrice': totalPrice,
        'weightLabel': weightLabel,
        'imageAsset': imageAsset,
        'status': status.name,
        'progress': progress,
        'paymentMethod': paymentMethod,
      };

  factory LikaOrder.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String? ?? OrderStatus.inTransit.name;
    final parsedStatus = OrderStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => OrderStatus.inTransit,
    );
    return LikaOrder(
      resiCode: json['resiCode'] as String? ?? '',
      title: json['title'] as String? ?? 'Pesanan LIKA',
      category: json['category'] as String? ?? 'Pasar Rakyat',
      recipientName: json['recipientName'] as String? ?? 'Sobat Agro',
      recipientRole: json['recipientRole'] as String? ?? 'Pembeli',
      destinationAddress: json['destinationAddress'] as String? ?? '',
      originLabel: json['originLabel'] as String? ?? 'Kota Batu, Malang',
      driverStatus: json['driverStatus'] as String? ?? '',
      etaLabel: json['etaLabel'] as String? ?? '',
      totalPrice: json['totalPrice'] as int? ?? 0,
      weightLabel: json['weightLabel'] as String? ?? '1 item',
      imageAsset: json['imageAsset'] as String? ?? AppAssets.marketApel,
      status: parsedStatus,
      progress: (json['progress'] as num?)?.toDouble() ?? 0.5,
      paymentMethod: json['paymentMethod'] as String? ?? 'QRIS',
    );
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
    driverStatus: 'Simulasi pengiriman: Jalur Batu – Trawas',
    etaLabel: 'Estimasi offline: ±1 hari',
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
    driverStatus: 'E-Tiket lokal terkonfirmasi',
    etaLabel: 'Besok, 08:30 WIB',
    totalPrice: 50000,
    weightLabel: '2 Tiket',
    imageAsset: AppAssets.kebunCakka,
    status: OrderStatus.confirmed,
    progress: 0.9,
    paymentMethod: 'E-wallet',
  ),
];

class OrdersNotifier extends Notifier<List<LikaOrder>> {
  @override
  List<LikaOrder> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(StorageKeys.ordersJson);
    if (raw == null || raw.isEmpty) {
      return _seedOrders;
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final parsed = list
          .whereType<Map<String, dynamic>>()
          .map(LikaOrder.fromJson)
          .where((o) => o.resiCode.isNotEmpty)
          .toList();
      return parsed.isEmpty ? _seedOrders : parsed;
    } catch (_) {
      return _seedOrders;
    }
  }

  Future<void> _persist(List<LikaOrder> orders) async {
    final encoded = jsonEncode(orders.map((o) => o.toJson()).toList());
    await ref
        .read(sharedPreferencesProvider)
        .setString(StorageKeys.ordersJson, encoded);
  }

  Future<void> addOrder(LikaOrder order) async {
    if (state.any((o) => o.resiCode == order.resiCode)) return;
    final next = [order, ...state];
    state = next;
    await _persist(next);
  }

  Future<bool> confirmReceipt(String resiCode) async {
    final targetIdx = state.indexWhere((o) => o.resiCode == resiCode);
    if (targetIdx < 0) return false;
    if (state[targetIdx].status == OrderStatus.completed) return false;

    final next = state.map((o) {
      if (o.resiCode != resiCode) return o;
      return o.copyWith(
        status: OrderStatus.completed,
        progress: 1.0,
        driverStatus: 'Pesanan telah dikonfirmasi diterima',
        etaLabel: 'Selesai',
      );
    }).toList();
    state = next;
    await _persist(next);
    return true;
  }
}

final ordersProvider = NotifierProvider<OrdersNotifier, List<LikaOrder>>(
  OrdersNotifier.new,
);
