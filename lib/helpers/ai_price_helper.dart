/// ============================================================================
/// AI PRICE RECOMMENDATION HELPER (REKOMENDASI HARGA HASIL PANEN)
/// ============================================================================
/// Menghitung rekomendasi harga pasar optimal berdasarkan:
/// 1. Jenis komoditas pertanian
/// 2. Bobot / kuantitas hasil panen (Kg)
/// 3. Kualitas / Grade (Standar, Grade A / Super, Organik)
/// 4. Wilayah sentra produksi
/// ============================================================================
class AiPriceResult {
  final int recommendedTotal;
  final int minTotal;
  final int maxTotal;
  final int pricePerKg;
  final String analysisSummary;

  const AiPriceResult({
    required this.recommendedTotal,
    required this.minTotal,
    required this.maxTotal,
    required this.pricePerKg,
    required this.analysisSummary,
  });
}

class AiPriceHelper {
  static final Map<String, int> _basePricePerKg = {
    'beras': 13500,
    'padi': 7200,
    'gabah': 6800,
    'cabai': 38000,
    'cabe': 38000,
    'jagung': 5400,
    'bawang': 33000,
    'tomat': 9500,
    'kopi': 85000,
    'kedelai': 11500,
    'melon': 18000,
    'kentang': 14000,
    'wortel': 11000,
  };

  static AiPriceResult recommendPrice({
    required String commodity,
    required double weightKg,
    required String grade,
    required String location,
  }) {
    final lower = commodity.toLowerCase();
    int baseKg = 15000;
    String matchedLabel = 'Komoditas Umum';

    for (final entry in _basePricePerKg.entries) {
      if (lower.contains(entry.key)) {
        baseKg = entry.value;
        matchedLabel = entry.key[0].toUpperCase() + entry.key.substring(1);
        break;
      }
    }

    double gradeMultiplier = 1.0;
    if (grade.contains('Super') || grade.contains('Grade A')) {
      gradeMultiplier = 1.12;
    } else if (grade.contains('Organik')) {
      gradeMultiplier = 1.22;
    }

    // Faktor wilayah (sentra Jawa Barat / Timur / Tengah)
    double regionMultiplier = 1.0;
    final locLower = location.toLowerCase();
    if (locLower.contains('jakarta') || locLower.contains('bandung')) {
      regionMultiplier = 1.06;
    } else if (locLower.contains('jawa')) {
      regionMultiplier = 1.02;
    }

    final effectiveKg = (baseKg * gradeMultiplier * regionMultiplier).round();
    final safeWeight = weightKg <= 0 ? 100.0 : weightKg;

    final rawTotal = effectiveKg * safeWeight;
    final recommendedTotal = ((rawTotal / 10000).round() * 10000).clamp(50000, 999999999);
    final minTotal = ((recommendedTotal * 0.92) / 10000).round() * 10000;
    final maxTotal = ((recommendedTotal * 1.10) / 10000).round() * 10000;

    return AiPriceResult(
      recommendedTotal: recommendedTotal,
      minTotal: minTotal,
      maxTotal: maxTotal,
      pricePerKg: effectiveKg,
      analysisSummary:
          'Analisis AI ($matchedLabel • $grade): Harga pasar rata-rata Rp ${_formatNum(effectiveKg)}/kg untuk ${safeWeight.toStringAsFixed(0)} Kg di wilayah ${location.isEmpty ? 'Indonesia' : location}.',
    );
  }

  /// Mengekstrak angka Kg dari teks seperti "250 Kg" atau "100"
  static double parseWeightKg(String qtyText) {
    final match = RegExp(r'(\d+(?:[.,]\d+)?)').firstMatch(qtyText);
    if (match == null) return 100.0;
    final numStr = match.group(1)!.replaceAll(',', '.');
    return double.tryParse(numStr) ?? 100.0;
  }

  static String formatRupiah(int amount) => 'Rp ${_formatNum(amount)}';

  static String _formatNum(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final reverseIdx = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIdx > 1 && reverseIdx % 3 == 1) {
        buffer.write('.');
      }
    }
    return buffer.toString();
  }
}
