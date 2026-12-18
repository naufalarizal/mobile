import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../helpers/ai_price_helper.dart';
import '../../helpers/investment_store.dart';
import '../../theme/panenara_theme.dart';

/// ============================================================================
/// HALAMAN RIWAYAT INVESTASI PEMBELI
/// ============================================================================
/// Menampilkan daftar proyek yang didanai, total dana yang diinvestasikan,
/// status pendanaan, perkembangan proyek, dan laporan hasil investasi.
/// ============================================================================
class RiwayatInvestasiPembeliScreen extends StatelessWidget {
  const RiwayatInvestasiPembeliScreen({super.key});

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
          'Riwayat Investasi Saya',
          style: GoogleFonts.bricolageGrotesque(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: ValueListenableBuilder<List<Map<String, dynamic>>>(
        valueListenable: InvestmentStore.projects,
        builder: (context, allProjects, _) {
          final funded =
              allProjects.where((p) => p['isFundedByMe'] == true).toList();

          return Column(
            children: [
              ValueListenableBuilder<int>(
                valueListenable: InvestmentStore.totalPortofolio,
                builder: (_, total, _) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF258149), Color(0xFF1C6040)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Dana Diinvestasikan',
                        style: GoogleFonts.schibstedGrotesk(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AiPriceHelper.formatRupiah(total),
                        style: GoogleFonts.bricolageGrotesque(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: funded.isEmpty
                    ? Center(
                        child: Text(
                          'Belum ada proyek investasi yang Anda danai.',
                          style: GoogleFonts.schibstedGrotesk(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                        itemCount: funded.length,
                        itemBuilder: (ctx, i) {
                          final p = funded[i];
                          final reports = p['progressReports'] as List<dynamic>;
                          final latestReport = reports.isNotEmpty
                              ? reports.first as Map<String, dynamic>
                              : null;

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        p['title'] as String,
                                        style: GoogleFonts.bricolageGrotesque(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.bold,
                                          color: PanenaraTheme.textDark,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: PanenaraTheme.badgeGreenBg,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'ROI ${p['roi']}',
                                        style: GoogleFonts.schibstedGrotesk(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                          color: PanenaraTheme.primaryGreen,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${p['location']} • Bagi Hasil ${p['profitShareScheme']}',
                                  style: GoogleFonts.schibstedGrotesk(
                                    fontSize: 11.5,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                if (latestReport != null)
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF7FAF7),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'Perkembangan (${latestReport['progressPercent']}%): ${latestReport['stage']} — ${latestReport['description']}',
                                      style: GoogleFonts.schibstedGrotesk(
                                        fontSize: 11.5,
                                        color: PanenaraTheme.textDark,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 8),
                                Text(
                                  'Laporan Hasil: ${p['harvestOutcome']}',
                                  style: GoogleFonts.schibstedGrotesk(
                                    fontSize: 11.5,
                                    color: PanenaraTheme.primaryGreen,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
