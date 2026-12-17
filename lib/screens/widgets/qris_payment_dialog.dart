import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../helpers/ai_price_helper.dart';
import '../../theme/panenara_theme.dart';

/// ============================================================================
/// DIALOG ALUR PEMBAYARAN QRIS PANENARA
/// ============================================================================
/// Menampilkan QR Code pembayaran QRIS beserta rincian:
/// - Nominal transaksi
/// - Biaya administrasi tetap (Rp 5.000)
/// - Total pembayaran QRIS
/// ============================================================================
Future<bool> showQrisPaymentDialog(
  BuildContext context, {
  required String title,
  required int baseAmount,
  required int adminFee,
}) async {
  final int totalAmount = baseAmount + adminFee;
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: PanenaraTheme.badgeGreenBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.qr_code_2_rounded,
              color: PanenaraTheme.primaryGreen,
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Pembayaran QRIS',
              style: GoogleFonts.bricolageGrotesque(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: PanenaraTheme.textDark,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.schibstedGrotesk(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: PanenaraTheme.textDark,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 110,
                  color: PanenaraTheme.textDark,
                ),
                const SizedBox(height: 6),
                Text(
                  'NMID: ID102617082026PNR',
                  style: GoogleFonts.schibstedGrotesk(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F8F5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _qrisRow('Nominal Transaksi', AiPriceHelper.formatRupiah(baseAmount)),
                const SizedBox(height: 4),
                _qrisRow('Biaya Admin Panenara', AiPriceHelper.formatRupiah(adminFee)),
                const Divider(height: 12),
                _qrisRow(
                  'Total Tagihan QRIS',
                  AiPriceHelper.formatRupiah(totalAmount),
                  highlight: true,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: PanenaraTheme.primaryGreen,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(
            'Konfirmasi Sudah Bayar',
            style: GoogleFonts.schibstedGrotesk(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );
  return result == true;
}

Widget _qrisRow(String label, String value, {bool highlight = false}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: GoogleFonts.schibstedGrotesk(
          fontSize: 11.5,
          color: Colors.grey.shade600,
        ),
      ),
      Text(
        value,
        style: GoogleFonts.schibstedGrotesk(
          fontSize: highlight ? 13 : 12,
          fontWeight: FontWeight.bold,
          color: highlight ? PanenaraTheme.primaryGreen : PanenaraTheme.textDark,
        ),
      ),
    ],
  );
}
