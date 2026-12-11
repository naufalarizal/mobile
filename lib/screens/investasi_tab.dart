import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/panenara_theme.dart';
import 'widgets/panenara_animated_widgets.dart';

/// ============================================================================
/// MODUL 5: INVESTASI PERTANIAN & PENDANAAN PROYEK (STATEFUL INTERAKTIF)
/// ============================================================================
/// Pengguna dapat:
/// - Memfilter proyek pertanian berdasarkan kategori (Semua, Padi, Sayuran, Buah, Palawija)
/// - Menekan tombol "Danai Proyek" untuk membuka formulir pendanaan proyek tani
/// - Memilih nominal pendanaan, melihat simulasi estimasi imbal hasil (ROI),
///   memilih metode pembayaran, serta memperbarui portofolio secara langsung.
/// ============================================================================
class InvestasiTab extends StatefulWidget {
  const InvestasiTab({super.key});

  @override
  State<InvestasiTab> createState() => _InvestasiTabState();
}

class _InvestasiTabState extends State<InvestasiTab> {
  String _selectedCategory = 'Semua';
  int _totalPortofolio = 12500000;
  int _activeProjectsCount = 5;
  final int _completedProjectsCount = 12;

  final List<String> _categories = const [
    'Semua',
    'Padi',
    'Sayuran',
    'Buah',
    'Palawija',
  ];

  final List<Map<String, dynamic>> _projects = [
    {
      'title': 'Padi Organik Ciherang',
      'category': 'Padi',
      'location': 'Subang, Jawa Barat',
      'targetAmount': 45000000,
      'collectedAmount': 32400000,
      'roi': '14 - 16%',
      'roiMid': 0.15,
      'duration': '45 hari',
      'farmer': 'Poktan Tani Makmur Subang',
      'icon': Icons.grass_rounded,
    },
    {
      'title': 'Jagung Hibrida Bisi-18',
      'category': 'Palawija',
      'location': 'Grobogan, Jawa Tengah',
      'targetAmount': 60000000,
      'collectedAmount': 28800000,
      'roi': '16 - 19%',
      'roiMid': 0.175,
      'duration': '60 hari',
      'farmer': 'Koperasi Agro Grobogan',
      'icon': Icons.yard_rounded,
    },
    {
      'title': 'Cabai Rawit Merah Prima',
      'category': 'Sayuran',
      'location': 'Kediri, Jawa Timur',
      'targetAmount': 30000000,
      'collectedAmount': 26400000,
      'roi': '18 - 22%',
      'roiMid': 0.20,
      'duration': '30 hari',
      'farmer': 'Paguyuban Tani Pare',
      'icon': Icons.spa_rounded,
    },
    {
      'title': 'Bawang Merah Brebes',
      'category': 'Sayuran',
      'location': 'Brebes, Jawa Tengah',
      'targetAmount': 80000000,
      'collectedAmount': 28000000,
      'roi': '20 - 25%',
      'roiMid': 0.225,
      'duration': '75 hari',
      'farmer': 'Mitra Tani Brebes',
      'icon': Icons.local_florist_rounded,
    },
    {
      'title': 'Melon Golden Alisha',
      'category': 'Buah',
      'location': 'Kulon Progo, DI Yogyakarta',
      'targetAmount': 50000000,
      'collectedAmount': 31000000,
      'roi': '17 - 20%',
      'roiMid': 0.185,
      'duration': '65 hari',
      'farmer': 'Greenhouse Tani Sejahtera',
      'icon': Icons.eco_rounded,
    },
    {
      'title': 'Kedelai Non-GMO Organik',
      'category': 'Palawija',
      'location': 'Ngawi, Jawa Timur',
      'targetAmount': 55000000,
      'collectedAmount': 33550000,
      'roi': '15 - 18%',
      'roiMid': 0.165,
      'duration': '90 hari',
      'farmer': 'Poktan Sumber Rezeki',
      'icon': Icons.eco_rounded,
    },
  ];

  List<Map<String, dynamic>> get _filteredProjects {
    if (_selectedCategory == 'Semua') return _projects;
    return _projects
        .where((p) => p['category'] == _selectedCategory)
        .toList();
  }

  /// Memformat angka integer menjadi format Rupiah (Rp 12.500.000)
  String _formatRupiah(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final reverseIdx = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIdx > 1 && reverseIdx % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

  void _showFundingModal(Map<String, dynamic> project) {
    int selectedAmount = 1000000;
    final amountCtrl = TextEditingController(text: '1000000');
    String selectedPayment = 'Saldo Panenara';
    final List<int> quickAmounts = [500000, 1000000, 2500000, 5000000];
    final List<String> paymentMethods = [
      'Saldo Panenara',
      'Transfer Bank (VA)',
      'QRIS / E-Wallet',
    ];

    final int targetAmount = project['targetAmount'] as int;
    final int collectedAmount = project['collectedAmount'] as int;
    final int remainingAmount = (targetAmount - collectedAmount).clamp(0, targetAmount);
    final double roiMid = project['roiMid'] as double;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          final int parsedAmount =
              int.tryParse(amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
          final int estimatedProfit = (parsedAmount * roiMid).round();
          final int estimatedTotal = parsedAmount + estimatedProfit;

          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 20,
              left: 20,
              right: 20,
              top: 16,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Header Proyek
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: PanenaraTheme.badgeGreenBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          project['icon'] as IconData,
                          color: PanenaraTheme.primaryGreen,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project['title'] as String,
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: PanenaraTheme.textDark,
                              ),
                            ),
                            Text(
                              '${project['farmer']} • ${project['location']}',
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
                  const SizedBox(height: 14),

                  // Ringkasan Proyek
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F8F5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _miniStat('Estimasi ROI', project['roi'] as String),
                        _miniStat('Tenor Panen', project['duration'] as String),
                        _miniStat('Sisa Kebutuhan', _formatRupiah(remainingAmount)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Pilih Nominal Pendanaan
                  Text(
                    'Nominal Pendanaan',
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: PanenaraTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: quickAmounts.map((nominal) {
                      final bool isSelected = selectedAmount == nominal &&
                          parsedAmount == nominal;
                      return ChoiceChip(
                        label: Text(
                          _formatRupiah(nominal),
                          style: GoogleFonts.schibstedGrotesk(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : PanenaraTheme.textDark,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: PanenaraTheme.primaryGreen,
                        backgroundColor: const Color(0xFFF3F6F2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isSelected
                                ? PanenaraTheme.primaryGreen
                                : Colors.grey.shade300,
                          ),
                        ),
                        onSelected: (_) {
                          setModalState(() {
                            selectedAmount = nominal;
                            amountCtrl.text = nominal.toString();
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setModalState(() {
                      selectedAmount = 0;
                    }),
                    decoration: InputDecoration(
                      prefixText: 'Rp ',
                      hintText: 'Minimal Rp 100.000',
                      filled: true,
                      fillColor: const Color(0xFFF7FAF7),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Simulasi Estimasi Imbal Hasil
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: PanenaraTheme.badgeGreenBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Estimasi Bagi Hasil (${project['roi']})',
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 12,
                                color: PanenaraTheme.textDark,
                              ),
                            ),
                            Text(
                              '+${_formatRupiah(estimatedProfit)}',
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: PanenaraTheme.primaryGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Estimasi Diterima saat Panen',
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: PanenaraTheme.textDark,
                              ),
                            ),
                            Text(
                              _formatRupiah(estimatedTotal),
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: PanenaraTheme.primaryGreen,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Metode Pembayaran
                  Text(
                    'Metode Pembayaran',
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: PanenaraTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...paymentMethods.map((method) {
                    final bool isSelected = selectedPayment == method;
                    return InkWell(
                      onTap: () => setModalState(() => selectedPayment = method),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? PanenaraTheme.primaryGreen.withValues(alpha: 0.08)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? PanenaraTheme.primaryGreen
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              color: isSelected
                                  ? PanenaraTheme.primaryGreen
                                  : Colors.grey.shade500,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              method,
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: PanenaraTheme.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 12),

                  // Tombol Konfirmasi Pendanaan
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
                      onPressed: () {
                        if (parsedAmount < 100000) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Minimal pendanaan proyek adalah Rp 100.000.',
                                style: GoogleFonts.schibstedGrotesk(
                                  color: Colors.white,
                                ),
                              ),
                              backgroundColor: Colors.orange.shade800,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }

                        setState(() {
                          project['collectedAmount'] =
                              (collectedAmount + parsedAmount)
                                  .clamp(0, targetAmount);
                          _totalPortofolio += parsedAmount;
                          _activeProjectsCount += 1;
                        });

                        Navigator.pop(ctx);
                        _showFundingSuccessDialog(
                          projectTitle: project['title'] as String,
                          amount: parsedAmount,
                          paymentMethod: selectedPayment,
                          duration: project['duration'] as String,
                          estimatedTotal: estimatedTotal,
                        );
                      },
                      child: Text(
                        'Konfirmasi Pendanaan',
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
            ),
          );
        },
      ),
    );
  }

  void _showFundingSuccessDialog({
    required String projectTitle,
    required int amount,
    required String paymentMethod,
    required String duration,
    required int estimatedTotal,
  }) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: PanenaraTheme.primaryGreen.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_circle_rounded,
            color: PanenaraTheme.primaryGreen,
            size: 44,
          ),
        ),
        title: Text(
          'Pendanaan Berhasil!',
          textAlign: TextAlign.center,
          style: GoogleFonts.bricolageGrotesque(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: PanenaraTheme.textDark,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Anda telah mendanai proyek "$projectTitle". Portofolio Anda otomatis diperbarui.',
              textAlign: TextAlign.center,
              style: GoogleFonts.schibstedGrotesk(
                fontSize: 12.5,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F8F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _dialogRow('Dana Investasi', _formatRupiah(amount)),
                  const SizedBox(height: 6),
                  _dialogRow('Pembayaran', paymentMethod),
                  const SizedBox(height: 6),
                  _dialogRow('Estimasi Panen', duration),
                  const SizedBox(height: 6),
                  _dialogRow(
                    'Estimasi Kembali',
                    _formatRupiah(estimatedTotal),
                    highlight: true,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: PanenaraTheme.primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Selesai',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dialogRow(String label, String value, {bool highlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.schibstedGrotesk(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.schibstedGrotesk(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: highlight
                ? PanenaraTheme.primaryGreen
                : PanenaraTheme.textDark,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleProjects = _filteredProjects;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F2),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [PanenaraTheme.darkGreenBg, Color(0xFF19422B)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Investasi Pertanian',
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Danai proyek pertanian, panen keuntungan bersama.',
                      style: GoogleFonts.schibstedGrotesk(
                        fontSize: 12.5,
                        color: PanenaraTheme.textSubtle,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Portfolio Summary
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF288D50), Color(0xFF1A5A3C)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Portofolio Saya',
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 6),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              _formatRupiah(_totalPortofolio),
                              key: ValueKey(_totalPortofolio),
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _portfolioStat('Aktif', '$_activeProjectsCount'),
                              _vDivider(),
                              _portfolioStat(
                                'Selesai',
                                '$_completedProjectsCount',
                              ),
                              _vDivider(),
                              _portfolioStat('Total ROI', '+22.3%'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Filter chips (Interaktif per kategori)
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: _categories
                      .map((cat) => _filterChip(cat, _selectedCategory == cat))
                      .toList(),
                ),
              ),

              const SizedBox(height: 16),

              // Section Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Proyek Tersedia',
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: PanenaraTheme.textDark,
                      ),
                    ),
                    Text(
                      '${visibleProjects.length} Proyek',
                      style: GoogleFonts.schibstedGrotesk(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Project Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: List.generate(visibleProjects.length, (i) {
                    return FadeSlideIn(
                      key: ValueKey('${_selectedCategory}_${visibleProjects[i]['title']}'),
                      delayMs: (i * 55).clamp(0, 220),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _investCard(visibleProjects[i]),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _portfolioStat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.schibstedGrotesk(
              fontSize: 10.5,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _vDivider() => Container(
    width: 1,
    height: 32,
    color: Colors.white.withValues(alpha: 0.2),
  );

  Widget _filterChip(String label, bool selected) {
    return GestureDetector(
      onTap: () => setState(() => _selectedCategory = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? PanenaraTheme.primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? PanenaraTheme.primaryGreen
                : Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? PanenaraTheme.primaryGreen.withValues(alpha: 0.25)
                  : Colors.black.withValues(alpha: 0.04),
              blurRadius: selected ? 8 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: GoogleFonts.schibstedGrotesk(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Widget _investCard(Map<String, dynamic> project) {
    final int targetAmount = project['targetAmount'] as int;
    final int collectedAmount = project['collectedAmount'] as int;
    final double progress = (collectedAmount / targetAmount).clamp(0.0, 1.0);
    final String percent = '${(progress * 100).round()}%';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.055),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: PanenaraTheme.badgeGreenBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  project['icon'] as IconData,
                  color: PanenaraTheme.primaryGreen,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project['title'] as String,
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: PanenaraTheme.textDark,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: Colors.grey.shade500,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          project['location'] as String,
                          style: GoogleFonts.schibstedGrotesk(
                            fontSize: 11.5,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: PanenaraTheme.badgeGreenBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'ROI ${project['roi']}',
                  style: GoogleFonts.schibstedGrotesk(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: PanenaraTheme.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF7FAF7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _miniStat('Target', _formatRupiah(targetAmount)),
                _miniStat('Durasi', project['duration'] as String),
                _miniStat('Terkumpul', percent),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AnimatedProgressBar(value: progress, height: 7),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: ElevatedButton.icon(
              onPressed: () => _showFundingModal(project),
              icon: const Icon(
                Icons.volunteer_activism_rounded,
                size: 16,
                color: Colors.white,
              ),
              label: Text(
                'Danai Proyek',
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: PanenaraTheme.primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.schibstedGrotesk(
            fontSize: 10,
            color: Colors.grey.shade500,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.bricolageGrotesque(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: PanenaraTheme.textDark,
          ),
        ),
      ],
    );
  }
}
