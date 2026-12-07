import 'package:flutter/material.dart';
import '../theme/panenara_theme.dart';

/// ============================================================================
/// STORE DATA LELANG AKTIF (REACTIVE STATE DENGAN VALUENOTIFIER)
/// ============================================================================
/// Menyimpan daftar lelang yang sedang berlangsung agar lelang baru (beserta
/// foto hasil tani) yang dipasang dari Beranda maupun Tab Lelang langsung
/// tersinkronisasi secara real-time.
/// ============================================================================
class AuctionStore {
  static final ValueNotifier<List<Map<String, dynamic>>> activeAuctions =
      ValueNotifier<List<Map<String, dynamic>>>([
    {
      'title': 'Beras Premium Cianjur',
      'location': 'Cianjur, Jawa Barat',
      'image': 'assets/images/commodity_beras.jpg',
      'icon': Icons.grass_rounded,
      'status': 'Berlangsung',
      'statusColor': Colors.green,
      'qty': '250 Kg',
      'startPrice': 'Rp 2.950.000',
      'bid': 'Rp 3.200.000',
      'time': '01:24:38',
      'buttonText': 'Ajukan Penawaran',
      'buttonColor': PanenaraTheme.primaryGreen,
    },
    {
      'title': 'Cabai Merah Keriting Segar',
      'location': 'Temanggung, Jawa Tengah',
      'image': 'assets/images/commodity_cabai.jpg',
      'icon': Icons.spa_rounded,
      'status': 'Berlangsung',
      'statusColor': Colors.green,
      'qty': '100 Kg',
      'startPrice': 'Rp 720.000',
      'bid': 'Rp 850.000',
      'time': '00:48:12',
      'buttonText': 'Ajukan Penawaran',
      'buttonColor': PanenaraTheme.primaryGreen,
    },
    {
      'title': 'Jagung Pipil Kering Grade A',
      'location': 'Grobogan, Jawa Tengah',
      'image': 'assets/images/commodity_jagung.jpg',
      'icon': Icons.yard_rounded,
      'status': 'Berlangsung',
      'statusColor': Colors.green,
      'qty': '500 Kg',
      'startPrice': 'Rp 1.600.000',
      'bid': 'Rp 1.750.000',
      'time': '03:10:00',
      'buttonText': 'Ajukan Penawaran',
      'buttonColor': PanenaraTheme.primaryGreen,
    },
  ]);

  static void addAuction({
    required String title,
    required String qty,
    required String startPrice,
    required String location,
    String? imageFile,
    String? imageAsset,
  }) {
    final normalizedPrice = startPrice.startsWith('Rp') ? startPrice : 'Rp $startPrice';
    final updated = List<Map<String, dynamic>>.from(activeAuctions.value);
    updated.insert(0, {
      'title': title,
      'location': location.isEmpty ? 'Jawa Barat' : location,
      'image': imageAsset,
      'imageFile': imageFile,
      'icon': Icons.grass_rounded,
      'status': 'Berlangsung',
      'statusColor': Colors.green,
      'qty': qty,
      'startPrice': normalizedPrice,
      'bid': normalizedPrice,
      'time': '04:00:00',
      'buttonText': 'Ajukan Penawaran',
      'buttonColor': PanenaraTheme.primaryGreen,
    });
    activeAuctions.value = updated;
  }

  static void updateBid(Map<String, dynamic> targetItem, String newBid) {
    final updated = List<Map<String, dynamic>>.from(activeAuctions.value);
    final idx = updated.indexOf(targetItem);
    if (idx != -1) {
      updated[idx] = {
        ...updated[idx],
        'bid': newBid.startsWith('Rp') ? newBid : 'Rp $newBid',
      };
      activeAuctions.value = updated;
    }
  }
}
