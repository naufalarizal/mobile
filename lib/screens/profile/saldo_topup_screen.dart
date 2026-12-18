import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../helpers/ai_price_helper.dart';
import '../../helpers/transaction_store.dart';
import '../../theme/panenara_theme.dart';
import '../widgets/qris_payment_dialog.dart';

/// ============================================================================
/// HALAMAN SALDO PANENARA & TOP UP SALDO (KHUSUS PEMBELI)
/// ============================================================================
/// - Tab 0: Saldo Panenara (saldo saat ini, total saldo masuk, total saldo keluar)
/// - Tab 1: Top Up Saldo (via Rekening Bank Panenara atau QRIS, instruksi
///   pembayaran, dan status top up).
/// ============================================================================
class SaldoTopUpScreen extends StatefulWidget {
  final int initialTab;
  const SaldoTopUpScreen({super.key, this.initialTab = 0});

  @override
  State<SaldoTopUpScreen> createState() => _SaldoTopUpScreenState();
}

class _SaldoTopUpScreenState extends State<SaldoTopUpScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _topUpCtrl =
      TextEditingController(text: '500000');
  String _selectedTopUpMethod = 'QRIS';
  int _totalSaldoMasuk = 15000000;
  final List<Map<String, String>> _topUpHistory = [
    {
      'method': 'QRIS Panenara',
      'amount': 'Rp 2.000.000',
      'date': '05 Nov 2026',
      'status': 'Berhasil',
    },
    {
      'method': 'Rekening Bank Panenara (BCA)',
      'amount': 'Rp 5.000.000',
      'date': '20 Okt 2026',
      'status': 'Berhasil',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _topUpCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleTopUp() async {
    final amount = int.tryParse(
          _topUpCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
        ) ??
        0;
    if (amount < 50000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimal Top Up Saldo adalah Rp 50.000.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_selectedTopUpMethod == 'QRIS') {
      final paid = await showQrisPaymentDialog(
        context,
        title: 'Top Up Saldo Panenara',
        baseAmount: amount,
        adminFee: 0,
      );
      if (!paid) return;
    }

    if (!mounted) return;
    TransactionStore.saldoPanenara.value += amount;
    setState(() {
      _totalSaldoMasuk += amount;
      _topUpHistory.insert(0, {
        'method': _selectedTopUpMethod == 'QRIS'
            ? 'QRIS Panenara'
            : 'Rekening Bank Panenara',
        'amount': AiPriceHelper.formatRupiah(amount),
        'date': 'Hari ini',
        'status': 'Berhasil',
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Top Up ${AiPriceHelper.formatRupiah(amount)} berhasil masuk ke Saldo Panenara!',
        ),
        backgroundColor: PanenaraTheme.primaryGreen,
      ),
    );
  }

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
          'Dompet & Top Up Saldo',
          style: GoogleFonts.bricolageGrotesque(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: PanenaraTheme.goldAccent,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: GoogleFonts.schibstedGrotesk(
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
          tabs: const [
            Tab(text: 'Saldo Panenara'),
            Tab(text: 'Top Up Saldo'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSaldoTab(),
          _buildTopUpTab(),
        ],
      ),
    );
  }

  Widget _buildSaldoTab() {
    return ValueListenableBuilder<int>(
      valueListenable: TransactionStore.saldoPanenara,
      builder: (_, saldo, _) {
        final int totalKeluar = (_totalSaldoMasuk - saldo).clamp(0, _totalSaldoMasuk);
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF258149), Color(0xFF174B32)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saldo Panenara Saat Ini',
                      style: GoogleFonts.schibstedGrotesk(
                        fontSize: 12.5,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AiPriceHelper.formatRupiah(saldo),
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _saldoStat(
                            'Total Saldo Masuk',
                            AiPriceHelper.formatRupiah(_totalSaldoMasuk),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _saldoStat(
                            'Total Saldo Keluar',
                            AiPriceHelper.formatRupiah(totalKeluar),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: PanenaraTheme.primaryGreen,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () => _tabController.animateTo(1),
                  icon: const Icon(Icons.add_card_rounded, color: Colors.white),
                  label: Text(
                    'Top Up Saldo Sekarang',
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _saldoStat(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.schibstedGrotesk(
              fontSize: 11,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopUpTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nominal Top Up',
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: PanenaraTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _topUpCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              prefixText: 'Rp ',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Pilih Metode Top Up',
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: PanenaraTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),
          ...['QRIS', 'Rekening Bank Panenara'].map((m) {
            final sel = _selectedTopUpMethod == m;
            return GestureDetector(
              onTap: () => setState(() => _selectedTopUpMethod = m),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: sel ? PanenaraTheme.primaryGreen : Colors.grey.shade300,
                    width: sel ? 1.8 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      sel
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: sel ? PanenaraTheme.primaryGreen : Colors.grey,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m,
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            m == 'QRIS'
                                ? 'Scan QRIS instan, saldo langsung bertambah'
                                : 'Transfer ke BCA 8810-2026-991 a.n. PT Panenara Digital',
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
              ),
            );
          }),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: PanenaraTheme.primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: _handleTopUp,
              child: Text(
                'Proses Top Up Saldo',
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Status Riwayat Top Up',
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: PanenaraTheme.textDark,
            ),
          ),
          const SizedBox(height: 8),
          ..._topUpHistory.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['method']!,
                        style: GoogleFonts.schibstedGrotesk(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        item['date']!,
                        style: GoogleFonts.schibstedGrotesk(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        item['amount']!,
                        style: GoogleFonts.bricolageGrotesque(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: PanenaraTheme.primaryGreen,
                        ),
                      ),
                      Text(
                        item['status']!,
                        style: GoogleFonts.schibstedGrotesk(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: PanenaraTheme.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
