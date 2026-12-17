import 'package:flutter/material.dart';
import 'ai_price_helper.dart';

/// ============================================================================
/// STORE RIWAYAT TRANSAKSI, LELANG, BELANJA MARKETPLACE & INVESTASI
/// ============================================================================
/// Mencatat seluruh aktivitas transaksi pengguna secara real-time:
/// - Pembelian langsung hasil pertanian di Marketplace
/// - Penawaran / transaksi pada Pasar Lelang
/// - Pendanaan proyek Investasi pertanian
/// - Penarikan dana
/// ============================================================================
class TransactionStore {
  static final ValueNotifier<List<Map<String, dynamic>>> transactions =
      ValueNotifier<List<Map<String, dynamic>>>([
    {
      'title': 'Lelang: Beras Premium Cianjur (250 Kg)',
      'buyer': 'Poktan Sari Tani • Penawaran Masuk',
      'date': '08 Nov 2026, 14:20',
      'amount': 'Rp 3.200.000',
      'isIncome': false,
      'category': 'Lelang',
      'status': 'Selesai',
      'invoice': 'INV/20261108/PNR/0892',
      'icon': Icons.gavel_rounded,
    },
    {
      'title': 'Investasi: Padi Organik Ciherang',
      'buyer': 'Poktan Tani Makmur Subang (ROI 14-16%)',
      'date': '01 Nov 2026, 10:15',
      'amount': '+ Rp 1.850.000',
      'isIncome': true,
      'category': 'Investasi',
      'status': 'Bagi Hasil Selesai',
      'invoice': 'INV/20261101/INV/0411',
      'icon': Icons.trending_up_rounded,
    },
    {
      'title': 'Belanja Tani: Cabai Merah Keriting (10 Kg)',
      'buyer': 'Pak Slamet Riyadi • Temanggung',
      'date': '30 Okt 2026, 16:05',
      'amount': '- Rp 380.000',
      'isIncome': false,
      'category': 'Belanja',
      'status': 'Dikirim',
      'invoice': 'INV/20261030/MKT/0521',
      'icon': Icons.shopping_bag_rounded,
    },
    {
      'title': 'Penarikan Dana ke Bank BRI',
      'buyer': 'Rek. 0123-****-5678 (Budi Santoso)',
      'date': '28 Okt 2026, 09:30',
      'amount': '- Rp 2.500.000',
      'isIncome': false,
      'category': 'Penarikan',
      'status': 'Berhasil',
      'invoice': 'WD/20261028/BRI/9012',
      'icon': Icons.account_balance_wallet_rounded,
    },
    {
      'title': 'Lelang: Jagung Pipil Kering (500 Kg)',
      'buyer': 'Kelompok Tani Makmur • Grobogan',
      'date': '15 Okt 2026, 16:45',
      'amount': '- Rp 1.750.000',
      'isIncome': false,
      'category': 'Lelang',
      'status': 'Menang Lelang',
      'invoice': 'INV/20261015/PNR/0312',
      'icon': Icons.gavel_rounded,
    },
    {
      'title': 'Investasi: Melon Golden Alisha',
      'buyer': 'Greenhouse Tani Sejahtera (Tenor 65 hari)',
      'date': '05 Okt 2026, 11:10',
      'amount': '- Rp 2.500.000',
      'isIncome': false,
      'category': 'Investasi',
      'status': 'Aktif Berjalan',
      'invoice': 'INV/20261005/INV/7741',
      'icon': Icons.volunteer_activism_rounded,
    },
  ]);

  static void addTransaction({
    required String title,
    required String partner,
    required int amountInt,
    required String category,
    required String status,
    required IconData icon,
    bool isIncome = false,
  }) {
    final prefix = isIncome ? '+ ' : '- ';
    final code = category == 'Investasi'
        ? 'INV'
        : (category == 'Lelang'
            ? 'AUC'
            : (category == 'Belanja' ? 'MKT' : 'WD'));
    final ts = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    final updated = List<Map<String, dynamic>>.from(transactions.value);
    updated.insert(0, {
      'title': title,
      'buyer': partner,
      'date': 'Hari ini, Baru saja',
      'amount': '$prefix${AiPriceHelper.formatRupiah(amountInt)}',
      'isIncome': isIncome,
      'category': category,
      'status': status,
      'invoice': 'INV/2026/$code/$ts',
      'icon': icon,
    });
    transactions.value = updated;
  }
}
