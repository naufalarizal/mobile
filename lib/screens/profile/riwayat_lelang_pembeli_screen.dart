import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../helpers/auction_store.dart';
import '../../theme/panenara_theme.dart';

/// ============================================================================
/// HALAMAN RIWAYAT LELANG PEMBELI
/// ============================================================================
/// Menampilkan lelang yang sedang diikuti, riwayat penawaran, status menang/kalah,
/// serta detail transaksi lelang.
/// ============================================================================
class RiwayatLelangPembeliScreen extends StatelessWidget {
  const RiwayatLelangPembeliScreen({super.key});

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
          'Riwayat Lelang Saya',
          style: GoogleFonts.bricolageGrotesque(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: AuctionStore.auctions,
        builder: (context, allAuctions, _) {
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: allAuctions.length,
            itemBuilder: (ctx, i) {
              final auc = allAuctions[i];
              final status = auc['status'] as String;
              final history = auc['bidHistory'] as List<dynamic>;
              final bool userBid = history.any((h) => (h as Map)['isSelf'] == true);
              final String bidStatusLabel = status == 'Selesai'
                  ? (userBid ? 'Menang Lelang' : 'Lelang Berakhir')
                  : (userBid ? 'Penawaran Tertinggi Anda' : status);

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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            auc['title'] as String,
                            style: GoogleFonts.bricolageGrotesque(
                              fontSize: 14.5,
                              fontWeight: FontWeight.bold,
                              color: PanenaraTheme.textDark,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: userBid
                                ? PanenaraTheme.badgeGreenBg
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            bidStatusLabel,
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: userBid
                                  ? PanenaraTheme.primaryGreen
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${auc['seller']} • ${auc['location']} • ${auc['qty']}',
                      style: GoogleFonts.schibstedGrotesk(
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Harga Awal: ${auc['startPrice']}',
                          style: GoogleFonts.schibstedGrotesk(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        Text(
                          'Tertinggi: ${auc['bid']}',
                          style: GoogleFonts.bricolageGrotesque(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: PanenaraTheme.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Total ${history.length} riwayat penawaran masuk',
                      style: GoogleFonts.schibstedGrotesk(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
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
