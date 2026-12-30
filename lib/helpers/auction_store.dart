import 'package:flutter/material.dart';
import '../theme/panenara_theme.dart';
import 'ai_price_helper.dart';
import 'transaction_store.dart';

/// ============================================================================
/// STORE SISTEM LELANG LENGKAP (REAL-TIME STATE DENGAN VALUENOTIFIER)
/// ============================================================================
/// Mendukung:
/// - Pembuatan & pengelolaan listing hasil pertanian oleh Petani (buat, edit, tutup, hapus)
/// - Pengajuan penawaran oleh Pembeli maupun Petani (untuk lelang pengguna lain)
/// - Tracking: Harga Awal, Harga Tertinggi, Jumlah Penawar, Countdown,
///   Riwayat Penawaran, dan Status Lelang (Berlangsung, Akan Datang, Selesai).
/// ============================================================================
class AuctionStore {
  static final ValueNotifier<List<Map<String, dynamic>>> auctions =
      ValueNotifier<List<Map<String, dynamic>>>([
    {
      'id': 'auc_1',
      'title': 'Beras Premium Cianjur',
      'category': 'Padi',
      'grade': 'Grade A / Super',
      'location': 'Cianjur, Jawa Barat',
      'seller': 'Poktan Sari Tani',
      'description': 'Beras pulen varietas premium hasil panen sawah irigasi Cianjur, kadar air 14%, bebas pemutih & siap kirim karungan.',
      'isOwner': false,
      'image': 'assets/images/commodity_beras.jpg',
      'icon': Icons.grass_rounded,
      'status': 'Berlangsung',
      'statusColor': Colors.green,
      'qty': '250 Kg',
      'startPriceInt': 2950000,
      'startPrice': 'Rp 2.950.000',
      'highestBidInt': 3200000,
      'bid': 'Rp 3.200.000',
      'bidderCount': 4,
      'endTime': DateTime.now().add(const Duration(hours: 1, minutes: 24, seconds: 38)),
      'bidHistory': <Map<String, dynamic>>[
        {'bidder': 'CV Berkah Pangan', 'amountInt': 3200000, 'amount': 'Rp 3.200.000', 'time': '5 mnt lalu', 'isSelf': false},
        {'bidder': 'Toko Beras Jaya', 'amountInt': 3100000, 'amount': 'Rp 3.100.000', 'time': '18 mnt lalu', 'isSelf': false},
        {'bidder': 'Katering Nusantara', 'amountInt': 3000000, 'amount': 'Rp 3.000.000', 'time': '35 mnt lalu', 'isSelf': false},
        {'bidder': 'UD Sumber Makmur', 'amountInt': 2950000, 'amount': 'Rp 2.950.000', 'time': '1 jam lalu', 'isSelf': false},
      ],
    },
    {
      'id': 'auc_2',
      'title': 'Cabai Merah Keriting Segar',
      'category': 'Sayuran',
      'grade': 'Grade A / Super',
      'location': 'Temanggung, Jawa Tengah',
      'seller': 'Pak Slamet Riyadi',
      'description': 'Cabai merah keriting petik pagi dari dataran tinggi Temanggung, warna merah cerah merata dan tahan simpan.',
      'isOwner': false,
      'image': 'assets/images/commodity_cabai.jpg',
      'icon': Icons.spa_rounded,
      'status': 'Berlangsung',
      'statusColor': Colors.green,
      'qty': '100 Kg',
      'startPriceInt': 3400000,
      'startPrice': 'Rp 3.400.000',
      'highestBidInt': 3850000,
      'bid': 'Rp 3.850.000',
      'bidderCount': 3,
      'endTime': DateTime.now().add(const Duration(minutes: 48, seconds: 12)),
      'bidHistory': <Map<String, dynamic>>[
        {'bidder': 'Pasar Induk Kramat', 'amountInt': 3850000, 'amount': 'Rp 3.850.000', 'time': '3 mnt lalu', 'isSelf': false},
        {'bidder': 'Sambal Nusantara', 'amountInt': 3650000, 'amount': 'Rp 3.650.000', 'time': '22 mnt lalu', 'isSelf': false},
        {'bidder': 'Resto Padang Jaya', 'amountInt': 3450000, 'amount': 'Rp 3.450.000', 'time': '40 mnt lalu', 'isSelf': false},
      ],
    },
    {
      'id': 'auc_3',
      'title': 'Jagung Pipil Kering Grade A',
      'category': 'Palawija',
      'grade': 'Grade A / Super',
      'location': 'Grobogan, Jawa Tengah',
      'seller': 'Kelompok Tani Makmur',
      'description': 'Jagung pipil kuning kadar air kering giling (±14%), cocok untuk pakan ternak maupun industri pangan.',
      'isOwner': false,
      'image': 'assets/images/commodity_jagung.jpg',
      'icon': Icons.yard_rounded,
      'status': 'Berlangsung',
      'statusColor': Colors.green,
      'qty': '500 Kg',
      'startPriceInt': 2500000,
      'startPrice': 'Rp 2.500.000',
      'highestBidInt': 2750000,
      'bid': 'Rp 2.750.000',
      'bidderCount': 2,
      'endTime': DateTime.now().add(const Duration(hours: 3, minutes: 10)),
      'bidHistory': <Map<String, dynamic>>[
        {'bidder': 'PT Pakan Ternak', 'amountInt': 2750000, 'amount': 'Rp 2.750.000', 'time': '12 mnt lalu', 'isSelf': false},
        {'bidder': 'CV Agro Feed', 'amountInt': 2600000, 'amount': 'Rp 2.600.000', 'time': '45 mnt lalu', 'isSelf': false},
      ],
    },
    {
      'id': 'auc_4',
      'title': 'Kopi Arabika Gayo Aceh',
      'category': 'Perkebunan',
      'grade': 'Organik',
      'location': 'Aceh Tengah, Aceh',
      'seller': 'Koperasi Gayo Lestari',
      'description': 'Biji kopi Arabika Gayo petik merah, proses semi-washed dengan aroma floral & body seimbang khas dataran tinggi Aceh.',
      'isOwner': false,
      'icon': Icons.local_cafe_rounded,
      'status': 'Akan Datang',
      'statusColor': Colors.orange,
      'qty': '150 Kg',
      'startPriceInt': 12000000,
      'startPrice': 'Rp 12.000.000',
      'highestBidInt': 12000000,
      'bid': 'Rp 12.000.000',
      'bidderCount': 0,
      'endTime': DateTime.now().add(const Duration(hours: 18)),
      'bidHistory': <Map<String, dynamic>>[],
    },
    {
      'id': 'auc_5',
      'title': 'Beras Pandan Wangi Organik',
      'category': 'Padi',
      'grade': 'Organik',
      'location': 'Cianjur, Jawa Barat',
      'seller': 'Poktan Hijau Lestari',
      'isOwner': false,
      'image': 'assets/images/commodity_beras.jpg',
      'icon': Icons.grass_rounded,
      'status': 'Selesai',
      'statusColor': Colors.grey,
      'qty': '400 Kg',
      'startPriceInt': 5200000,
      'startPrice': 'Rp 5.200.000',
      'highestBidInt': 6150000,
      'bid': 'Rp 6.150.000',
      'bidderCount': 6,
      'endTime': DateTime.now().subtract(const Duration(hours: 2)),
      'bidHistory': <Map<String, dynamic>>[
        {'bidder': 'Hotel Grand Nusantara', 'amountInt': 6150000, 'amount': 'Rp 6.150.000', 'time': '2 jam lalu', 'isSelf': false},
        {'bidder': 'Pasar Modern BSD', 'amountInt': 5900000, 'amount': 'Rp 5.900.000', 'time': '3 jam lalu', 'isSelf': false},
      ],
    },
  ]);

  static List<Map<String, dynamic>> byStatus(String status) {
    return auctions.value.where((a) => a['status'] == status).toList();
  }

  static List<Map<String, dynamic>> myListings() {
    return auctions.value.where((a) => a['isOwner'] == true).toList();
  }

  static void addAuction({
    required String title,
    required String qty,
    required int startPriceInt,
    required String location,
    String grade = 'Grade A / Super',
    String category = 'Hasil Tani',
    int durationHours = 4,
    String? imageFile,
    String? imageAsset,
    String seller = 'Budi Santoso (Anda)',
    String description = '',
  }) {
    final priceFormatted = AiPriceHelper.formatRupiah(startPriceInt);
    final updated = List<Map<String, dynamic>>.from(auctions.value);
    updated.insert(0, {
      'id': 'auc_${DateTime.now().millisecondsSinceEpoch}',
      'title': title,
      'category': category,
      'grade': grade,
      'location': location.isEmpty ? 'Jawa Barat' : location,
      'seller': seller,
      'description': description,
      'isOwner': true,
      'image': imageAsset,
      'imageFile': imageFile,
      'icon': Icons.grass_rounded,
      'status': 'Berlangsung',
      'statusColor': Colors.green,
      'qty': qty,
      'startPriceInt': startPriceInt,
      'startPrice': priceFormatted,
      'highestBidInt': startPriceInt,
      'bid': priceFormatted,
      'bidderCount': 0,
      'endTime': DateTime.now().add(Duration(hours: durationHours)),
      'bidHistory': <Map<String, dynamic>>[],
    });
    auctions.value = updated;
  }

  static void updateAuction({
    required String id,
    required String title,
    required String qty,
    required int startPriceInt,
    required String location,
    required String grade,
    String? description,
  }) {
    final updated = List<Map<String, dynamic>>.from(auctions.value);
    final idx = updated.indexWhere((a) => a['id'] == id);
    if (idx != -1) {
      final item = Map<String, dynamic>.from(updated[idx]);
      final currentHighest = item['highestBidInt'] as int;
      item['title'] = title;
      item['qty'] = qty;
      item['location'] = location;
      item['grade'] = grade;
      if (description != null) {
        item['description'] = description;
      }
      item['startPriceInt'] = startPriceInt;
      item['startPrice'] = AiPriceHelper.formatRupiah(startPriceInt);
      if ((item['bidderCount'] as int) == 0 || startPriceInt > currentHighest) {
        item['highestBidInt'] = startPriceInt;
        item['bid'] = AiPriceHelper.formatRupiah(startPriceInt);
      }
      updated[idx] = item;
      auctions.value = updated;
    }
  }

  static void closeAuction(String id) {
    final updated = List<Map<String, dynamic>>.from(auctions.value);
    final idx = updated.indexWhere((a) => a['id'] == id);
    if (idx != -1) {
      final item = Map<String, dynamic>.from(updated[idx]);
      item['status'] = 'Selesai';
      item['statusColor'] = Colors.grey;
      item['endTime'] = DateTime.now();
      updated[idx] = item;
      auctions.value = updated;
    }
  }

  static void deleteAuction(String id) {
    final updated = auctions.value.where((a) => a['id'] != id).toList();
    auctions.value = updated;
  }

  /// Mengajukan penawaran baru; mengembalikan pesan error jika nominal tidak valid
  static String? placeBid({
    required String id,
    required String bidderName,
    required int amountInt,
  }) {
    final updated = List<Map<String, dynamic>>.from(auctions.value);
    final idx = updated.indexWhere((a) => a['id'] == id);
    if (idx == -1) return 'Lelang tidak ditemukan.';

    final item = Map<String, dynamic>.from(updated[idx]);
    if (item['status'] != 'Berlangsung') {
      return 'Lelang ini tidak sedang berlangsung.';
    }

    final currentHighest = item['highestBidInt'] as int;
    if (amountInt <= currentHighest) {
      return 'Penawaran harus lebih tinggi dari ${AiPriceHelper.formatRupiah(currentHighest)}.';
    }

    final history = List<Map<String, dynamic>>.from(
      item['bidHistory'] as List<dynamic>,
    );
    history.insert(0, {
      'bidder': bidderName,
      'amountInt': amountInt,
      'amount': AiPriceHelper.formatRupiah(amountInt),
      'time': 'Baru saja',
      'isSelf': true,
    });

    item['highestBidInt'] = amountInt;
    item['bid'] = AiPriceHelper.formatRupiah(amountInt);
    item['bidderCount'] = (item['bidderCount'] as int) + 1;
    item['bidHistory'] = history;
    item['buttonColor'] = PanenaraTheme.primaryGreen;

    updated[idx] = item;
    auctions.value = updated;

    TransactionStore.addTransaction(
      title: 'Penawaran Lelang: ${item['title']} (${item['qty']})',
      partner: '${item['seller']} • ${item['location']}',
      amountInt: amountInt,
      adminFeeInt: TransactionStore.fixedAdminFee,
      category: 'Lelang',
      status: 'Penawaran Tertinggi',
      icon: Icons.gavel_rounded,
      isIncome: false,
    );
    return null;
  }

  static String formatCountdown(DateTime endTime, String status) {
    if (status == 'Selesai') return 'Berakhir';
    final diff = endTime.difference(DateTime.now());
    if (diff.isNegative) return '00:00:00';
    final hours = diff.inHours.toString().padLeft(2, '0');
    final mins = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final secs = (diff.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$mins:$secs';
  }
}
