import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../helpers/investment_store.dart';
import '../helpers/transaction_store.dart';
import '../helpers/user_session.dart';
import '../theme/panenara_theme.dart';
import 'widgets/panenara_animated_widgets.dart';
import 'widgets/qris_payment_dialog.dart';

/// ============================================================================
/// MODUL 5: INVESTASI PERTANIAN & MANAJEMEN PROYEK PETANI
/// ============================================================================
/// Fitur lengkap:
/// - Investor/Pembeli: Filter kategori, Danai Proyek, simulasi ROI, pantau perkembangan
/// - Petani: Membuat proyek investasi pertanian baru, menentukan target pendanaan,
///   menentukan skema pembagian hasil, memantau investor, dan mengelola laporan
///   perkembangan proyek.
/// ============================================================================
class InvestasiTab extends StatefulWidget {
  const InvestasiTab({super.key});

  @override
  State<InvestasiTab> createState() => _InvestasiTabState();
}

class _InvestasiTabState extends State<InvestasiTab> {
  String _selectedCategory = 'Semua';
  final int _completedProjectsCount = 0;

  final List<String> _categories = const [
    'Semua',
    'Investasi Saya',
    'Padi',
    'Sayuran',
    'Buah',
    'Palawija',
    'Proyek Saya',
  ];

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

  /// ── BUAT PROYEK INVESTASI PERTANIAN (KHUSUS PETANI) ──────────────────
  void _handleCreateProjectAttempt() {
    if (!UserSession.ensureRegistered(
      context,
      actionLabel: 'membuat proyek investasi pertanian',
    )) {
      return;
    }
    if (UserSession.isPembeli) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          icon: const Icon(Icons.block_rounded, color: Colors.orange, size: 44),
          title: Text(
            'Khusus Akun Petani',
            textAlign: TextAlign.center,
            style: GoogleFonts.bricolageGrotesque(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: PanenaraTheme.textDark,
            ),
          ),
          content: Text(
            'Akun Pembeli dapat mendanai proyek investasi yang tersedia, sedangkan pembuatan proyek budidaya baru hanya tersedia untuk akun Petani.',
            textAlign: TextAlign.center,
            style: GoogleFonts.schibstedGrotesk(
              fontSize: 13,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: PanenaraTheme.primaryGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Mengerti', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      );
      return;
    }

    _showCreateProjectModal();
  }

  Future<Map<String, dynamic>?> _showRabItemDialog({
    Map<String, dynamic>? existing,
  }) async {
    final nameCtrl = TextEditingController(
      text: existing?['name'] as String? ?? '',
    );
    final unitCtrl = TextEditingController(
      text: existing?['unit'] as String? ?? '1 Paket',
    );
    final amountCtrl = TextEditingController(
      text: existing != null ? '${existing['amount']}' : '',
    );

    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          existing == null ? 'Tambah Item RAB' : 'Ubah Item RAB',
          style: GoogleFonts.bricolageGrotesque(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: PanenaraTheme.textDark,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Nama Kebutuhan (misal: Bibit / Pupuk)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: unitCtrl,
                decoration: InputDecoration(
                  labelText: 'Volume / Satuan (misal: 50 Kg, 1 Paket)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Anggaran Biaya (Rp)',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Batal',
              style: GoogleFonts.schibstedGrotesk(color: Colors.grey.shade700),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: PanenaraTheme.primaryGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              final name = nameCtrl.text.trim();
              final unit = unitCtrl.text.trim();
              final amount = int.tryParse(
                    amountCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
                  ) ??
                  0;
              if (name.isEmpty || amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Isi nama kebutuhan & nominal biaya lebih dari Rp 0.',
                      style: GoogleFonts.schibstedGrotesk(color: Colors.white),
                    ),
                    backgroundColor: Colors.red.shade700,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }
              Navigator.pop(ctx, {
                'name': name,
                'unit': unit.isEmpty ? '1 Paket' : unit,
                'amount': amount,
              });
            },
            child: Text(
              'Simpan',
              style: GoogleFonts.schibstedGrotesk(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateProjectModal() {
    final titleCtrl = TextEditingController();
    final locationCtrl = TextEditingController(text: 'Subang, Jawa Barat');
    final targetCtrl = TextEditingController(text: '50000000');
    final durationCtrl = TextEditingController(text: '60 hari');
    String selectedCategory = 'Padi';
    String selectedScheme = '60% Investor : 40% Petani';
    String selectedRoi = '15 - 18%';
    double selectedRoiMid = 0.165;
    String selectedRisk = 'Risiko Rendah';

    final List<Map<String, dynamic>> rabItems = [
      {'name': 'Bibit / Benih Unggul', 'unit': '1 Paket', 'amount': 10000000},
      {'name': 'Pupuk & Nutrisi Lahan', 'unit': '1 Paket', 'amount': 15000000},
      {'name': 'Pengolahan Lahan & Irigasi', 'unit': '1 Paket', 'amount': 12500000},
      {'name': 'Tenaga Kerja & Panen', 'unit': '1 Musim', 'amount': 12500000},
    ];

    final List<String> categories = ['Padi', 'Sayuran', 'Buah', 'Palawija'];
    final List<String> risks = ['Risiko Rendah', 'Risiko Sedang'];
    final List<Map<String, dynamic>> schemes = [
      {'label': '60% Investor : 40% Petani', 'roi': '15 - 18%', 'mid': 0.165},
      {'label': '70% Investor : 30% Petani', 'roi': '18 - 22%', 'mid': 0.20},
      {'label': '50% Investor : 50% Petani', 'roi': '12 - 15%', 'mid': 0.135},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) => Container(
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: PanenaraTheme.primaryGreen.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.agriculture_rounded,
                        color: PanenaraTheme.primaryGreen,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Buat Proyek Investasi Tani',
                            style: GoogleFonts.bricolageGrotesque(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: PanenaraTheme.textDark,
                            ),
                          ),
                          Text(
                            'Tentukan target pendanaan & skema pembagian hasil.',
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
                const SizedBox(height: 16),

                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama Proyek Pertanian (misal: Padi Pandan Wangi)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedCategory,
                        decoration: InputDecoration(
                          labelText: 'Kategori',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                        items: categories
                            .map((c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c, style: GoogleFonts.schibstedGrotesk(fontSize: 13)),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) setModalState(() => selectedCategory = val);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: durationCtrl,
                        decoration: InputDecoration(
                          labelText: 'Tenor / Durasi',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: locationCtrl,
                  decoration: InputDecoration(
                    labelText: 'Lokasi Lahan Proyek',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: targetCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setModalState(() {}),
                  decoration: InputDecoration(
                    labelText: 'Target Pendanaan Proyek (Rp)',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 14),

                // ── RENCANA ANGGARAN BIAYA (RAB) ──────────────────────────
                Builder(
                  builder: (_) {
                    final int totalRab = rabItems.fold<int>(
                      0,
                      (sum, item) => sum + (item['amount'] as int),
                    );
                    final int currentTarget = int.tryParse(
                          targetCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
                        ) ??
                        0;
                    final bool isSynced = totalRab > 0 && totalRab == currentTarget;

                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F9F5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: PanenaraTheme.primaryGreen.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.receipt_long_rounded,
                                size: 18,
                                color: PanenaraTheme.primaryGreen,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Rencana Anggaran Biaya (RAB)',
                                  style: GoogleFonts.bricolageGrotesque(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: PanenaraTheme.textDark,
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: () async {
                                  final created = await _showRabItemDialog();
                                  if (created != null) {
                                    setModalState(() => rabItems.add(created));
                                  }
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: PanenaraTheme.primaryGreen,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.add_rounded,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 3),
                                      Text(
                                        'Tambah',
                                        style: GoogleFonts.schibstedGrotesk(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (rabItems.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                'Belum ada rincian RAB. Tekan "+ Tambah" untuk mengisi anggaran.',
                                style: GoogleFonts.schibstedGrotesk(
                                  fontSize: 11.5,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            )
                          else
                            ...rabItems.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final item = entry.value;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.grey.shade200),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['name'] as String,
                                            style: GoogleFonts.schibstedGrotesk(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: PanenaraTheme.textDark,
                                            ),
                                          ),
                                          Text(
                                            '${item['unit']} • ${_formatRupiah(item['amount'] as int)}',
                                            style: GoogleFonts.schibstedGrotesk(
                                              fontSize: 11,
                                              color: PanenaraTheme.primaryGreen,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(4),
                                      icon: Icon(
                                        Icons.edit_outlined,
                                        size: 16,
                                        color: Colors.grey.shade700,
                                      ),
                                      onPressed: () async {
                                        final edited = await _showRabItemDialog(
                                          existing: item,
                                        );
                                        if (edited != null) {
                                          setModalState(() => rabItems[idx] = edited);
                                        }
                                      },
                                    ),
                                    const SizedBox(width: 4),
                                    IconButton(
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(4),
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        size: 16,
                                        color: Colors.red.shade600,
                                      ),
                                      onPressed: () {
                                        setModalState(() => rabItems.removeAt(idx));
                                      },
                                    ),
                                  ],
                                ),
                              );
                            }),
                          const Divider(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total RAB',
                                    style: GoogleFonts.schibstedGrotesk(
                                      fontSize: 11,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                  Text(
                                    _formatRupiah(totalRab),
                                    style: GoogleFonts.bricolageGrotesque(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.bold,
                                      color: PanenaraTheme.primaryGreen,
                                    ),
                                  ),
                                ],
                              ),
                              if (isSynced)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: PanenaraTheme.lightMint,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.check_circle_rounded,
                                        size: 13,
                                        color: PanenaraTheme.primaryGreen,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Sesuai Target',
                                        style: GoogleFonts.schibstedGrotesk(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.bold,
                                          color: PanenaraTheme.primaryGreen,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    side: const BorderSide(
                                      color: PanenaraTheme.primaryGreen,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: totalRab <= 0
                                      ? null
                                      : () {
                                          setModalState(() {
                                            targetCtrl.text = totalRab.toString();
                                          });
                                        },
                                  child: Text(
                                    'Samakan Target Dana',
                                    style: GoogleFonts.schibstedGrotesk(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: PanenaraTheme.primaryGreen,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),

                Text(
                  'Skema Pembagian Hasil',
                  style: GoogleFonts.schibstedGrotesk(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: PanenaraTheme.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                ...schemes.map((s) {
                  final label = s['label'] as String;
                  final bool isSelected = selectedScheme == label;
                  return InkWell(
                    onTap: () {
                      setModalState(() {
                        selectedScheme = label;
                        selectedRoi = s['roi'] as String;
                        selectedRoiMid = s['mid'] as double;
                      });
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                            size: 19,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              label,
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 12.5,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                color: PanenaraTheme.textDark,
                              ),
                            ),
                          ),
                          Text(
                            'ROI ${s['roi']}',
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: PanenaraTheme.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),

                Text(
                  'Tingkat Risiko Proyek',
                  style: GoogleFonts.schibstedGrotesk(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: PanenaraTheme.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: risks.map((r) {
                    final isSel = selectedRisk == r;
                    return ChoiceChip(
                      label: Text(r),
                      selected: isSel,
                      selectedColor: PanenaraTheme.primaryGreen,
                      labelStyle: GoogleFonts.schibstedGrotesk(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSel ? Colors.white : PanenaraTheme.textDark,
                      ),
                      onSelected: (_) => setModalState(() => selectedRisk = r),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PanenaraTheme.primaryGreen,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    onPressed: () {
                      final title = titleCtrl.text.trim();
                      final target = int.tryParse(
                            targetCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
                          ) ??
                          0;
                      final totalRab = rabItems.fold<int>(
                        0,
                        (sum, item) => sum + (item['amount'] as int),
                      );
                      if (title.isEmpty || target < 1000000) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Harap isi nama proyek & target pendanaan minimal Rp 1.000.000.',
                              style: GoogleFonts.schibstedGrotesk(color: Colors.white),
                            ),
                            backgroundColor: Colors.red.shade700,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      if (rabItems.isEmpty || totalRab <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Harap isi minimal 1 item Rencana Anggaran Biaya (RAB).',
                              style: GoogleFonts.schibstedGrotesk(color: Colors.white),
                            ),
                            backgroundColor: Colors.red.shade700,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }

                      InvestmentStore.addProject(
                        title: title,
                        category: selectedCategory,
                        location: locationCtrl.text.trim(),
                        targetAmount: target,
                        profitShareScheme: selectedScheme,
                        roi: selectedRoi,
                        roiMid: selectedRoiMid,
                        riskLevel: selectedRisk,
                        duration: durationCtrl.text.trim().isEmpty
                            ? '60 hari'
                            : durationCtrl.text.trim(),
                        rabItems: List<Map<String, dynamic>>.from(rabItems),
                      );

                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Proyek "$title" berhasil diterbitkan untuk pendanaan!',
                            style: GoogleFonts.schibstedGrotesk(color: Colors.white),
                          ),
                          backgroundColor: PanenaraTheme.primaryGreen,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: const Icon(Icons.publish_rounded, color: Colors.white, size: 18),
                    label: Text(
                      'Terbitkan Proyek Investasi',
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
        ),
      ),
    );
  }

  /// ── MODAL PANTAU INVESTOR & KELOLA LAPORAN PERKEMBANGAN PROYEK ────────
  void _showMonitorAndReportModal(Map<String, dynamic> project) {
    final String projectId = project['id'] as String;
    final stageCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    int reportPercent = 50;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DefaultTabController(
        length: 3,
        child: StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return ValueListenableBuilder<List<Map<String, dynamic>>>(
              valueListenable: InvestmentStore.projects,
              builder: (_, allProjects, _) {
                final current = allProjects.firstWhere(
                  (p) => p['id'] == projectId,
                  orElse: () => project,
                );
                final investors = current['investors'] as List<dynamic>;
                final reports = current['progressReports'] as List<dynamic>;
                final rabItems = (current['rabItems'] as List<dynamic>?) ?? const [];

                return Container(
                  height: MediaQuery.of(modalCtx).size.height * 0.82,
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 16,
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
                  child: Column(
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
                      const SizedBox(height: 12),
                      Text(
                        current['title'] as String,
                        style: GoogleFonts.bricolageGrotesque(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: PanenaraTheme.textDark,
                        ),
                      ),
                      Text(
                        'Skema: ${current['profitShareScheme']}',
                        style: GoogleFonts.schibstedGrotesk(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: PanenaraTheme.primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 38,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F6F2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TabBar(
                          dividerColor: Colors.transparent,
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicator: BoxDecoration(
                            color: PanenaraTheme.primaryGreen,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          labelColor: Colors.white,
                          unselectedLabelColor: Colors.grey.shade700,
                          labelStyle: GoogleFonts.schibstedGrotesk(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          tabs: [
                            Tab(text: 'Investor (${investors.length})'),
                            Tab(text: 'RAB (${rabItems.length})'),
                            Tab(text: 'Laporan (${reports.length})'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: TabBarView(
                          children: [
                            // TAB 1: PANTAU INVESTOR
                            investors.isEmpty
                                ? Center(
                                    child: Text(
                                      'Belum ada investor yang mendanai proyek ini.',
                                      style: GoogleFonts.schibstedGrotesk(
                                        fontSize: 12.5,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: investors.length,
                                    itemBuilder: (_, idx) {
                                      final inv = investors[idx] as Map<String, dynamic>;
                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 10),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF7FAF7),
                                          borderRadius: BorderRadius.circular(12),
                                          border: Border.all(color: Colors.grey.shade200),
                                        ),
                                        child: Row(
                                          children: [
                                            CircleAvatar(
                                              radius: 18,
                                              backgroundColor: PanenaraTheme.badgeGreenBg,
                                              child: const Icon(
                                                Icons.person_rounded,
                                                color: PanenaraTheme.primaryGreen,
                                                size: 18,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    inv['name'] as String,
                                                    style: GoogleFonts.schibstedGrotesk(
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                  Text(
                                                    '${inv['date']} • ${inv['method']}',
                                                    style: GoogleFonts.schibstedGrotesk(
                                                      fontSize: 11,
                                                      color: Colors.grey.shade600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Text(
                                              _formatRupiah(inv['amount'] as int),
                                              style: GoogleFonts.bricolageGrotesque(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.bold,
                                                color: PanenaraTheme.primaryGreen,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),

                            // TAB 2: RINCIAN RENCANA ANGGARAN BIAYA (RAB)
                            rabItems.isEmpty
                                ? Center(
                                    child: Text(
                                      'Rincian RAB belum tersedia untuk proyek ini.',
                                      style: GoogleFonts.schibstedGrotesk(
                                        fontSize: 12.5,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  )
                                : Builder(
                                    builder: (_) {
                                      final int totalRab = rabItems.fold<int>(
                                        0,
                                        (sum, e) => sum + ((e as Map<String, dynamic>)['amount'] as int),
                                      );
                                      return ListView(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(14),
                                            margin: const EdgeInsets.only(bottom: 12),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF3F6F2),
                                              borderRadius: BorderRadius.circular(14),
                                              border: Border.all(
                                                color: PanenaraTheme.primaryGreen.withValues(alpha: 0.2),
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Total Rencana Anggaran (RAB)',
                                                      style: GoogleFonts.schibstedGrotesk(
                                                        fontSize: 11.5,
                                                        color: Colors.grey.shade700,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 2),
                                                    Text(
                                                      _formatRupiah(totalRab),
                                                      style: GoogleFonts.bricolageGrotesque(
                                                        fontSize: 17,
                                                        fontWeight: FontWeight.bold,
                                                        color: PanenaraTheme.primaryGreen,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 5,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: PanenaraTheme.lightMint,
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                  child: Text(
                                                    '${rabItems.length} Komponen',
                                                    style: GoogleFonts.schibstedGrotesk(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.bold,
                                                      color: PanenaraTheme.primaryGreen,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          ...rabItems.map((entry) {
                                            final item = entry as Map<String, dynamic>;
                                            final int amount = item['amount'] as int;
                                            final double share = totalRab > 0 ? amount / totalRab : 0.0;
                                            final int pct = (share * 100).round();
                                            return Container(
                                              margin: const EdgeInsets.only(bottom: 10),
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(12),
                                                border: Border.all(color: Colors.grey.shade200),
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          item['name'] as String,
                                                          style: GoogleFonts.schibstedGrotesk(
                                                            fontSize: 13,
                                                            fontWeight: FontWeight.bold,
                                                            color: PanenaraTheme.textDark,
                                                          ),
                                                        ),
                                                      ),
                                                      Text(
                                                        _formatRupiah(amount),
                                                        style: GoogleFonts.bricolageGrotesque(
                                                          fontSize: 13.5,
                                                          fontWeight: FontWeight.bold,
                                                          color: PanenaraTheme.primaryGreen,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Text(
                                                        'Volume: ${item['unit']}',
                                                        style: GoogleFonts.schibstedGrotesk(
                                                          fontSize: 11.5,
                                                          color: Colors.grey.shade600,
                                                        ),
                                                      ),
                                                      Text(
                                                        '$pct% dari RAB',
                                                        style: GoogleFonts.schibstedGrotesk(
                                                          fontSize: 11,
                                                          fontWeight: FontWeight.w600,
                                                          color: Colors.grey.shade700,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 6),
                                                  ClipRRect(
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: LinearProgressIndicator(
                                                      value: share.clamp(0.0, 1.0),
                                                      minHeight: 5,
                                                      backgroundColor: Colors.grey.shade200,
                                                      color: PanenaraTheme.primaryGreen,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }),
                                        ],
                                      );
                                    },
                                  ),

                            // TAB 3: KELOLA & PANTAU LAPORAN PERKEMBANGAN & HASIL PROYEK
                            SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Info Risiko & Mitigasi
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: Colors.orange.withValues(alpha: 0.25),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.shield_outlined,
                                          size: 18,
                                          color: Colors.deepOrange,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                current['riskLevel'] as String? ?? 'Risiko Rendah',
                                                style: GoogleFonts.bricolageGrotesque(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.deepOrange.shade800,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                current['riskDetail'] as String? ??
                                                    'Didampingi tim agronomi Panenara.',
                                                style: GoogleFonts.schibstedGrotesk(
                                                  fontSize: 11.5,
                                                  color: Colors.grey.shade800,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),

                                  // Laporan Hasil Proyek
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: PanenaraTheme.badgeGreenBg,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.assessment_outlined,
                                          size: 18,
                                          color: PanenaraTheme.primaryGreen,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Laporan Hasil Proyek',
                                                style: GoogleFonts.bricolageGrotesque(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                  color: PanenaraTheme.primaryGreen,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                current['harvestOutcome'] as String? ??
                                                    'Dalam tahap budidaya berjalan.',
                                                style: GoogleFonts.schibstedGrotesk(
                                                  fontSize: 11.5,
                                                  color: PanenaraTheme.textDark,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Form Tambah Laporan Perkembangan (Hanya untuk Petani terdaftar)
                                  if (UserSession.isPetani) ...[
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF7FAF7),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: PanenaraTheme.primaryGreen.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Tambah Laporan Perkembangan',
                                            style: GoogleFonts.bricolageGrotesque(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.bold,
                                              color: PanenaraTheme.textDark,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          TextField(
                                            controller: stageCtrl,
                                            decoration: InputDecoration(
                                              hintText: 'Tahapan (misal: Pemupukan Minggu ke-3)',
                                              filled: true,
                                              fillColor: Colors.white,
                                              border: OutlineInputBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              contentPadding: const EdgeInsets.symmetric(
                                                horizontal: 12,
                                                vertical: 10,
                                              ),
                                            ),
                                          ),
                                        const SizedBox(height: 8),
                                        TextField(
                                          controller: descCtrl,
                                          maxLines: 2,
                                          decoration: InputDecoration(
                                            hintText: 'Deskripsi kondisi tanaman / progres lahan...',
                                            filled: true,
                                            fillColor: Colors.white,
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            contentPadding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Text(
                                              'Progres: $reportPercent%',
                                              style: GoogleFonts.schibstedGrotesk(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Expanded(
                                              child: Slider(
                                                value: reportPercent.toDouble(),
                                                min: 10,
                                                max: 100,
                                                divisions: 9,
                                                activeColor: PanenaraTheme.primaryGreen,
                                                onChanged: (v) => setModalState(
                                                  () => reportPercent = v.round(),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: PanenaraTheme.primaryGreen,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                            onPressed: () {
                                              if (stageCtrl.text.trim().isEmpty ||
                                                  descCtrl.text.trim().isEmpty) {
                                                return;
                                              }
                                              InvestmentStore.addProgressReport(
                                                projectId: projectId,
                                                stage: stageCtrl.text.trim(),
                                                description: descCtrl.text.trim(),
                                                progressPercent: reportPercent,
                                              );
                                              stageCtrl.clear();
                                              descCtrl.clear();
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Laporan perkembangan berhasil ditambahkan!'),
                                                  backgroundColor: PanenaraTheme.primaryGreen,
                                                ),
                                              );
                                            },
                                            child: const Text(
                                              'Publikasikan Laporan',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  ],

                                  // Daftar Laporan Perkembangan
                                  ...reports.map((r) {
                                    final rep = r as Map<String, dynamic>;
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.grey.shade200),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  rep['stage'] as String,
                                                  style: GoogleFonts.bricolageGrotesque(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: PanenaraTheme.textDark,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: PanenaraTheme.badgeGreenBg,
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  '${rep['progressPercent']}%',
                                                  style: GoogleFonts.schibstedGrotesk(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                    color: PanenaraTheme.primaryGreen,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            rep['date'] as String,
                                            style: GoogleFonts.schibstedGrotesk(
                                              fontSize: 10.5,
                                              color: Colors.grey.shade500,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            rep['description'] as String,
                                            style: GoogleFonts.schibstedGrotesk(
                                              fontSize: 12,
                                              color: Colors.grey.shade700,
                                              height: 1.35,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _showFundingModal(Map<String, dynamic> project) {
    if (!UserSession.ensureRegistered(
      context,
      actionLabel: 'mendanai proyek pertanian',
    )) {
      return;
    }
    if (UserSession.isPetani) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          icon: const Icon(Icons.block_rounded, color: Colors.orange, size: 44),
          title: Text(
            'Khusus Akun Pembeli',
            textAlign: TextAlign.center,
            style: GoogleFonts.bricolageGrotesque(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: PanenaraTheme.textDark,
            ),
          ),
          content: Text(
            'Akun Petani hanya dapat membuat proyek investasi, memantau investor, dan mengelola laporan perkembangan proyek.\n\nFitur "Danai Proyek" hanya tersedia untuk akun Pembeli.',
            textAlign: TextAlign.center,
            style: GoogleFonts.schibstedGrotesk(
              fontSize: 13,
              color: Colors.grey.shade700,
              height: 1.4,
            ),
          ),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: PanenaraTheme.primaryGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Mengerti', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      );
      return;
    }
    int selectedAmount = 1000000;
    final amountCtrl = TextEditingController(text: '1000000');
    String selectedPayment = 'Saldo Panenara';
    final List<int> quickAmounts = [500000, 1000000, 2500000, 5000000];
    final List<String> paymentMethods = [
      'Saldo Panenara',
      'QRIS',
    ];
    const int adminFee = TransactionStore.fixedAdminFee;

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
                              'Bagi Hasil (${project['profitShareScheme']})',
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 11.5,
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

                  // Metode Pembayaran (Hanya Saldo Panenara & QRIS)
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
                    final bool isSaldo = method == 'Saldo Panenara';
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
                            Icon(
                              isSaldo
                                  ? Icons.account_balance_wallet_rounded
                                  : Icons.qr_code_2_rounded,
                              color: PanenaraTheme.primaryGreen,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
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
                                  Text(
                                    isSaldo
                                        ? 'Saldo tersedia: ${_formatRupiah(TransactionStore.saldoPanenara.value)}'
                                        : 'Bayar instan via scan kode QRIS',
                                    style: GoogleFonts.schibstedGrotesk(
                                      fontSize: 11,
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
                  const SizedBox(height: 8),

                  // Rincian Biaya Sebelum Konfirmasi
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F8F5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        _dialogRow('Nominal investasi', _formatRupiah(parsedAmount)),
                        const SizedBox(height: 4),
                        _dialogRow('Biaya admin', _formatRupiah(adminFee)),
                        const Divider(height: 12),
                        _dialogRow(
                          'Total pembayaran',
                          _formatRupiah(parsedAmount + adminFee),
                          highlight: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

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
                      onPressed: () async {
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

                        final int totalToPay = parsedAmount + adminFee;
                        if (selectedPayment == 'Saldo Panenara') {
                          if (TransactionStore.saldoPanenara.value < totalToPay) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Saldo Panenara tidak mencukupi (Butuh ${_formatRupiah(totalToPay)}).',
                                  style: GoogleFonts.schibstedGrotesk(color: Colors.white),
                                ),
                                backgroundColor: Colors.red.shade700,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                        } else if (selectedPayment == 'QRIS') {
                          final paid = await showQrisPaymentDialog(
                            context,
                            title: 'Pendanaan ${project['title']}',
                            baseAmount: parsedAmount,
                            adminFee: adminFee,
                          );
                          if (!paid) return;
                        }

                        if (!mounted) return;
                        InvestmentStore.fundProject(
                          projectId: project['id'] as String,
                          investorName: 'Budi Santoso (Anda)',
                          amount: parsedAmount,
                          method: selectedPayment,
                        );

                        if (ctx.mounted) Navigator.pop(ctx);
                        _showFundingSuccessDialog(
                          projectTitle: project['title'] as String,
                          amount: parsedAmount,
                          adminFee: adminFee,
                          paymentMethod: selectedPayment,
                          duration: project['duration'] as String,
                          estimatedTotal: estimatedTotal,
                        );
                      },
                      child: Text(
                        selectedPayment == 'QRIS'
                            ? 'Lanjut Bayar via QRIS'
                            : 'Konfirmasi Pendanaan',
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
    required int adminFee,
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
                  _dialogRow('Nominal investasi', _formatRupiah(amount)),
                  const SizedBox(height: 6),
                  _dialogRow('Biaya admin', _formatRupiah(adminFee)),
                  const SizedBox(height: 6),
                  _dialogRow('Total pembayaran', _formatRupiah(amount + adminFee), highlight: true),
                  const Divider(height: 12),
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
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F2),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: PanenaraTheme.primaryGreen,
        elevation: 3,
        icon: const Icon(Icons.add_chart_rounded, color: Colors.white),
        label: Text(
          'Buat Proyek',
          style: GoogleFonts.schibstedGrotesk(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        onPressed: _handleCreateProjectAttempt,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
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
                      'Danai proyek pertanian, pantau progres & bagi hasil bersama.',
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
                          ValueListenableBuilder<int>(
                            valueListenable: InvestmentStore.totalPortofolio,
                            builder: (_, total, _) => AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: Text(
                                total == 0 ? 'Rp -' : _formatRupiah(total),
                                key: ValueKey(total),
                                style: GoogleFonts.bricolageGrotesque(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          ValueListenableBuilder<int>(
                            valueListenable: InvestmentStore.totalPortofolio,
                            builder: (_, total, _) => ValueListenableBuilder<int>(
                              valueListenable: InvestmentStore.activeCount,
                              builder: (_, active, _) => Row(
                                children: [
                                  _portfolioStat(
                                    'Aktif',
                                    active == 0 ? '-' : '$active',
                                  ),
                                  _vDivider(),
                                  _portfolioStat(
                                    'Selesai',
                                    _completedProjectsCount == 0
                                        ? '-'
                                        : '$_completedProjectsCount',
                                  ),
                                  _vDivider(),
                                  _portfolioStat(
                                    'Total ROI',
                                    total == 0 ? '-' : '+22.3%',
                                  ),
                                ],
                              ),
                            ),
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

              ValueListenableBuilder<List<Map<String, dynamic>>>(
                valueListenable: InvestmentStore.projects,
                builder: (_, allProjects, _) {
                  final visibleProjects = _selectedCategory == 'Semua'
                      ? allProjects
                      : (_selectedCategory == 'Proyek Saya'
                          ? allProjects.where((p) => p['isOwner'] == true).toList()
                          : (_selectedCategory == 'Investasi Saya'
                              ? allProjects.where((p) => p['isFundedByMe'] == true).toList()
                              : allProjects
                                  .where((p) => p['category'] == _selectedCategory)
                                  .toList()));

                  return Column(
                    children: [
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
                      if (visibleProjects.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Text(
                              _selectedCategory == 'Proyek Saya'
                                  ? 'Belum ada proyek yang Anda buat. Tekan "Buat Proyek" untuk memulai.'
                                  : 'Belum ada proyek pada kategori ini.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Column(
                            children: List.generate(visibleProjects.length, (i) {
                              return FadeSlideIn(
                                key: ValueKey(
                                  '${_selectedCategory}_${visibleProjects[i]['id']}',
                                ),
                                delayMs: (i * 50).clamp(0, 200),
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: _investCard(visibleProjects[i]),
                                ),
                              );
                            }),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 84),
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
    final int investorCount = (project['investors'] as List).length;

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
                        Expanded(
                          child: Text(
                            project['location'] as String,
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 11.5,
                              color: Colors.grey.shade500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: PanenaraTheme.goldAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.pie_chart_outline_rounded,
                  size: 14,
                  color: Color(0xFFB56E0C),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Bagi Hasil: ${project['profitShareScheme']} • $investorCount Investor',
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF8C5306),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: (project['riskLevel'] as String? ?? 'Risiko Rendah')
                            .contains('Rendah')
                        ? Colors.green.withValues(alpha: 0.14)
                        : Colors.orange.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    project['riskLevel'] as String? ?? 'Risiko Rendah',
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: (project['riskLevel'] as String? ?? 'Risiko Rendah')
                              .contains('Rendah')
                          ? Colors.green.shade800
                          : Colors.deepOrange.shade800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF7FAF7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _miniStat('Target Dana', _formatRupiah(targetAmount)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _miniStat('Terkumpul', _formatRupiah(collectedAmount)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _miniStat('Periode', project['duration'] as String),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _miniStat('Pendanaan', percent),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AnimatedProgressBar(value: progress, height: 7),
          const SizedBox(height: 12),
          ValueListenableBuilder<UserRole>(
            valueListenable: UserSession.currentRole,
            builder: (_, role, _) => Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 40,
                    child: OutlinedButton.icon(
                      onPressed: () => _showMonitorAndReportModal(project),
                      icon: const Icon(Icons.insights_rounded, size: 15),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Pantau & Laporan',
                          maxLines: 1,
                          style: GoogleFonts.schibstedGrotesk(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: PanenaraTheme.primaryGreen,
                        side: BorderSide(
                          color: PanenaraTheme.primaryGreen.withValues(alpha: 0.45),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ),
                ),
                if (role != UserRole.petani) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 40,
                      child: ElevatedButton.icon(
                        onPressed: () => _showFundingModal(project),
                        icon: const Icon(
                          Icons.volunteer_activism_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Danai Proyek',
                            maxLines: 1,
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: PanenaraTheme.primaryGreen,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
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
