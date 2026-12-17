import 'package:flutter/material.dart';
import 'ai_price_helper.dart';

/// ============================================================================
/// STORE RIWAYAT TRANSAKSI, BIAYA ADMIN PANENARA & SALDO PANENARA
/// ============================================================================
/// Mencatat seluruh aktivitas transaksi pengguna secara real-time:
/// - Biaya administrasi tetap Rp5.000 pada setiap transaksi pembeli
/// - Biaya admin dicatat terpisah dan masuk ke [totalAdminRevenue] Panenara
///   tanpa mengurangi nominal yang diterima petani atau dana investasi
/// - Saldo Panenara dikelola di [saldoPanenara].
/// ============================================================================
class TransactionStore {
  static const int fixedAdminFee = 5000;

  static final ValueNotifier<int> saldoPanenara = ValueNotifier<int>(15000000);
  static final ValueNotifier<int> totalAdminRevenue = ValueNotifier<int>(15000);

  static final ValueNotifier<List<Map<String, dynamic>>> transactions =
      ValueNotifier<List<Map<String, dynamic>>>([
    {
      'title': 'Lelang: Beras Premium Cianjur (250 Kg)',
      'buyer': 'Poktan Sari Tani • Penawaran Masuk',
      'date': '08 Nov 2026, 14:20',
      'amount': '- Rp 3.205.000',
      'baseAmount': 'Rp 3.200.000',
      'adminFee': 'Rp 5.000',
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
      'baseAmount': 'Rp 1.850.000',
      'adminFee': 'Rp 0',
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
      'amount': '- Rp 385.000',
      'baseAmount': 'Rp 380.000',
      'adminFee': 'Rp 5.000',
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
      'baseAmount': 'Rp 2.500.000',
      'adminFee': 'Rp 0',
      'isIncome': false,
      'category': 'Penarikan',
      'status': 'Berhasil',
      'invoice': 'WD/20261028/BRI/9012',
      'icon': Icons.account_balance_wallet_rounded,
    },
    {
      'title': 'Investasi: Melon Golden Alisha',
      'buyer': 'Greenhouse Tani Sejahtera (Tenor 65 hari)',
      'date': '05 Okt 2026, 11:10',
      'amount': '- Rp 2.505.000',
      'baseAmount': 'Rp 2.500.000',
      'adminFee': 'Rp 5.000',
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
    int adminFeeInt = 0,
    String paymentMethod = 'Saldo Panenara',
  }) {
    final totalInt = amountInt + adminFeeInt;
    final prefix = isIncome ? '+ ' : '- ';
    final code = category == 'Investasi'
        ? 'INV'
        : (category == 'Lelang'
            ? 'AUC'
            : (category == 'Belanja' ? 'MKT' : 'WD'));
    final ts = DateTime.now().millisecondsSinceEpoch.toString().substring(7);

    if (adminFeeInt > 0) {
      totalAdminRevenue.value += adminFeeInt;
    }
    if (!isIncome && paymentMethod == 'Saldo Panenara') {
      saldoPanenara.value = (saldoPanenara.value - totalInt).clamp(0, 999999999);
    }

    final updated = List<Map<String, dynamic>>.from(transactions.value);
    updated.insert(0, {
      'title': title,
      'buyer': partner,
      'date': 'Hari ini, Baru saja',
      'amount': '$prefix${AiPriceHelper.formatRupiah(totalInt)}',
      'baseAmount': AiPriceHelper.formatRupiah(amountInt),
      'adminFee': AiPriceHelper.formatRupiah(adminFeeInt),
      'isIncome': isIncome,
      'category': category,
      'status': status,
      'invoice': 'INV/2026/$code/$ts',
      'icon': icon,
    });
    transactions.value = updated;
  }
}
