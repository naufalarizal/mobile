import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../helpers/transaction_store.dart';
import '../../theme/panenara_theme.dart';

/// ============================================================================
/// HALAMAN RIWAYAT PEMBELIAN HASIL PERTANIAN (PEMBELI)
/// ============================================================================
class RiwayatPembelianScreen extends StatelessWidget {
  const RiwayatPembelianScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F2),
      appBar: AppBar(
        backgroundColor: PanenaraTheme.darkGreenBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Riwayat Pembelian',
          style: GoogleFonts.bricolageGrotesque(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: TransactionStore.transactions,
        builder: (context, allTx, _) {
          final purchases =
              allTx.where((t) => t['category'] == 'Belanja').toList();

          if (purchases.isEmpty) {
            return Center(
              child: Text(
                'Belum ada riwayat pembelian hasil pertanian.',
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: purchases.length,
            itemBuilder: (ctx, i) {
              final item = purchases[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: PanenaraTheme.badgeGreenBg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.shopping_bag_rounded,
                            color: PanenaraTheme.primaryGreen,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['title'] as String,
                                style: GoogleFonts.bricolageGrotesque(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: PanenaraTheme.textDark,
                                ),
                              ),
                              Text(
                                item['buyer'] as String,
                                style: GoogleFonts.schibstedGrotesk(
                                  fontSize: 11.5,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status Pengiriman',
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 10.5,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            Text(
                              item['status'] as String,
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: PanenaraTheme.primaryGreen,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Total Bayar (incl. admin)',
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 10.5,
                                color: Colors.grey.shade500,
                              ),
                            ),
                            Text(
                              item['amount'] as String,
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: PanenaraTheme.textDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
