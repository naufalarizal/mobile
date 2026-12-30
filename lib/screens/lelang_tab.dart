import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/panenara_theme.dart';
import '../helpers/user_session.dart';
import '../helpers/auction_store.dart';
import '../helpers/ai_price_helper.dart';
import '../helpers/transaction_store.dart';
import 'widgets/auction_form_sheet.dart';
import 'widgets/panenara_animated_widgets.dart';
import 'widgets/qris_payment_dialog.dart';

/// ============================================================================
/// MODUL 5: PASAR LELANG KOMODITAS LENGKAP (PETANI & PEMBELI)
/// ============================================================================
/// Fitur Lelang:
/// - Petani membuat & mengelola listing hasil pertanian / lelang
/// - Pembeli & Petani (pada lelang pengguna lain) dapat mengajukan penawaran
/// - Menampilkan: Harga Awal, Harga Tertinggi, Jumlah Penawar, Countdown live,
///   Riwayat Penawaran, dan Status Lelang (Berlangsung, Akan Datang, Selesai).
/// ============================================================================
class LelangTab extends StatefulWidget {
  const LelangTab({super.key});

  @override
  State<LelangTab> createState() => _LelangTabState();
}

class _LelangTabState extends State<LelangTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Timer? _countdownTimer;
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    // Timer 1 detik agar countdown lelang berjalan real-time
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  /// ── FITUR MELELANG HASIL TANI (Hanya untuk PETANI terdaftar) ───────────
  void _handleCreateAuctionAttempt() {
    if (!UserSession.ensureRegistered(
      context,
      actionLabel: 'membuat lelang hasil tani',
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
            'Akun Anda terdaftar sebagai Pembeli. Pembeli hanya dapat mengikuti pelelangan barang dan tidak dapat melelang hasil tani.\n\nSilakan daftar sebagai Petani untuk memasang komoditas lelang Anda.',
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

    showAuctionFormSheet(context);
  }

  /// ── PENGECEKAN PENAWARAN LELANG ───────────────────────────
  /// Pembeli: BISA menawar semua lelang berlangsung.
  /// Petani : BISA mengikuti lelang yang dibuat pengguna lain (isOwner == false),
  ///          tetapi TIDAK BISA menawar lelang miliknya sendiri (isOwner == true).
  void _handleBidAttempt(Map<String, dynamic> data) {
    if (!UserSession.ensureRegistered(
      context,
      actionLabel: 'mengajukan penawaran lelang',
    )) {
      return;
    }
    if (data['isOwner'] == true) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          icon: const Icon(Icons.info_outline_rounded, color: Colors.orange, size: 44),
          title: Text(
            'Listing Milik Anda',
            textAlign: TextAlign.center,
            style: GoogleFonts.bricolageGrotesque(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: PanenaraTheme.textDark,
            ),
          ),
          content: Text(
            'Anda tidak dapat mengajukan penawaran pada lelang hasil tani milik Anda sendiri.\n\nAnda dapat mengikuti lelang yang dibuat oleh petani lain.',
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

    _showBidDialog(data);
  }

  void _showBidDialog(Map<String, dynamic> data) {
    final int currentHighest = data['highestBidInt'] as int;
    final int suggestedBid = currentHighest + 100000;
    final bidCtrl = TextEditingController(text: suggestedBid.toString());
    String selectedPayment = 'Saldo Panenara';
    const int adminFee = TransactionStore.fixedAdminFee;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dlgCtx, setDlgState) {
          final parsed = int.tryParse(
                bidCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
              ) ??
              0;

          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Text(
              'Ajukan Penawaran',
              style: GoogleFonts.bricolageGrotesque(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['title'] as String,
                    style: GoogleFonts.schibstedGrotesk(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Harga awal: ${data['startPrice']}',
                    style: GoogleFonts.schibstedGrotesk(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  Text(
                    'Harga tertinggi saat ini: ${data['bid']} (${data['bidderCount']} penawar)',
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: PanenaraTheme.primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: bidCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setDlgState(() {}),
                    decoration: InputDecoration(
                      prefixText: 'Rp ',
                      hintText: 'Lebih tinggi dari ${data['bid']}',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Metode Pembayaran',
                    style: GoogleFonts.schibstedGrotesk(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: ['Saldo Panenara', 'QRIS'].map((method) {
                      final isSel = selectedPayment == method;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setDlgState(() => selectedPayment = method),
                          child: Container(
                            margin: EdgeInsets.only(right: method == 'Saldo Panenara' ? 8 : 0),
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? PanenaraTheme.primaryGreen.withValues(alpha: 0.1)
                                  : Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSel ? PanenaraTheme.primaryGreen : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              method,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 11.5,
                                fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                                color: isSel ? PanenaraTheme.primaryGreen : PanenaraTheme.textDark,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F8F5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Nominal penawaran', style: GoogleFonts.schibstedGrotesk(fontSize: 11.5, color: Colors.grey.shade600)),
                            Text(AiPriceHelper.formatRupiah(parsed), style: GoogleFonts.schibstedGrotesk(fontSize: 11.5, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Biaya admin', style: GoogleFonts.schibstedGrotesk(fontSize: 11.5, color: Colors.grey.shade600)),
                            Text(AiPriceHelper.formatRupiah(adminFee), style: GoogleFonts.schibstedGrotesk(fontSize: 11.5, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const Divider(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total pembayaran', style: GoogleFonts.schibstedGrotesk(fontSize: 12, fontWeight: FontWeight.bold)),
                            Text(
                              AiPriceHelper.formatRupiah(parsed + adminFee),
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: PanenaraTheme.primaryGreen,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: PanenaraTheme.primaryGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () async {
                  if (parsed <= currentHighest) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Penawaran harus lebih tinggi dari ${AiPriceHelper.formatRupiah(currentHighest)}.',
                          style: GoogleFonts.schibstedGrotesk(color: Colors.white),
                        ),
                        backgroundColor: Colors.red.shade700,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }

                  if (selectedPayment == 'QRIS') {
                    final paid = await showQrisPaymentDialog(
                      context,
                      title: 'Penawaran ${data['title']}',
                      baseAmount: parsed,
                      adminFee: adminFee,
                    );
                    if (!paid) return;
                  }

                  final bidderName = UserSession.isPetani
                      ? 'Budi Santoso (Petani)'
                      : (UserSession.isPembeli ? 'Budi Santoso' : 'Anda');
                  final err = AuctionStore.placeBid(
                    id: data['id'] as String,
                    bidderName: bidderName,
                    amountInt: parsed,
                  );

                  if (!mounted) return;
                  if (err != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(err, style: GoogleFonts.schibstedGrotesk(color: Colors.white)),
                        backgroundColor: Colors.red.shade700,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }

                  if (ctx.mounted) Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Tawaran ${AiPriceHelper.formatRupiah(parsed)} berhasil diajukan!',
                        style: GoogleFonts.schibstedGrotesk(color: Colors.white),
                      ),
                      backgroundColor: PanenaraTheme.primaryGreen,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: const Text('Kirim Tawaran', style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  /// ── MODAL DETAIL LELANG, RIWAYAT PENAWARAN & KELOLA LISTING ─────────
  void _showAuctionDetailModal(Map<String, dynamic> data) {
    final bool isOwner = data['isOwner'] == true;
    final String status = data['status'] as String;
    final Color statusColor = data['statusColor'] as Color;
    final List<dynamic> history = data['bidHistory'] as List<dynamic>;
    final String countdown = AuctionStore.formatCountdown(
      data['endTime'] as DateTime,
      status,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.85,
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
                  Expanded(
                    child: Text(
                      data['title'] as String,
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: PanenaraTheme.textDark,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: GoogleFonts.schibstedGrotesk(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${data['seller']} • ${data['location']} • ${data['qty']}',
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              if ((data['description'] as String? ?? '').trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF7F0),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: PanenaraTheme.primaryGreen.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.description_outlined,
                            size: 14,
                            color: PanenaraTheme.primaryGreen,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Deskripsi Hasil Panen',
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: PanenaraTheme.primaryGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        (data['description'] as String).trim(),
                        style: GoogleFonts.schibstedGrotesk(
                          fontSize: 12.5,
                          color: PanenaraTheme.textDark,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // Ringkasan Lelang: Harga Awal, Harga Tertinggi, Penawar, Countdown
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F8F5),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _infoColumn('Harga Awal', data['startPrice'] as String),
                        _infoColumn('Harga Tertinggi', data['bid'] as String, highlight: true),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(height: 1),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _infoColumn('Jumlah Penawar', '${data['bidderCount']} Penawar'),
                        _infoColumn('Countdown', countdown),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Riwayat Penawaran
              Text(
                'Riwayat Penawaran (${history.length})',
                style: GoogleFonts.bricolageGrotesque(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: PanenaraTheme.textDark,
                ),
              ),
              const SizedBox(height: 8),
              if (history.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Belum ada penawaran masuk. Jadilah penawar pertama!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                )
              else
                ...history.map((h) {
                  final item = h as Map<String, dynamic>;
                  final bool isTop = history.first == h;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isTop
                          ? PanenaraTheme.badgeGreenBg
                          : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isTop
                            ? PanenaraTheme.primaryGreen.withValues(alpha: 0.3)
                            : Colors.grey.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isTop ? Icons.emoji_events_rounded : Icons.person_outline_rounded,
                          size: 18,
                          color: isTop ? PanenaraTheme.primaryGreen : Colors.grey.shade600,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['bidder'] as String,
                                style: GoogleFonts.schibstedGrotesk(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: PanenaraTheme.textDark,
                                ),
                              ),
                              Text(
                                item['time'] as String,
                                style: GoogleFonts.schibstedGrotesk(
                                  fontSize: 10.5,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          item['amount'] as String,
                          style: GoogleFonts.bricolageGrotesque(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: isTop
                                ? PanenaraTheme.primaryGreen
                                : PanenaraTheme.textDark,
                          ),
                        ),
                      ],
                    ),
                  );
                }),

              const SizedBox(height: 16),

              // Tombol Aksi
              if (isOwner) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          showAuctionFormSheet(context, existingAuction: data);
                        },
                        icon: const Icon(Icons.edit_rounded, size: 16),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: PanenaraTheme.primaryGreen,
                          side: const BorderSide(color: PanenaraTheme.primaryGreen),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (status == 'Berlangsung')
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            AuctionStore.closeAuction(data['id'] as String);
                            Navigator.pop(ctx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Lelang telah ditutup.'),
                                backgroundColor: PanenaraTheme.primaryGreen,
                              ),
                            );
                          },
                          icon: const Icon(Icons.check_circle_outline, size: 16, color: Colors.white),
                          label: const Text('Tutup', style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: PanenaraTheme.primaryGreen,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () {
                        AuctionStore.deleteAuction(data['id'] as String);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Listing berhasil dihapus.'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      },
                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                      tooltip: 'Hapus Listing',
                    ),
                  ],
                ),
              ] else if (status == 'Berlangsung') ...[
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _handleBidAttempt(data);
                    },
                    icon: const Icon(Icons.gavel_rounded, size: 18, color: Colors.white),
                    label: Text(
                      'Ajukan Penawaran',
                      style: GoogleFonts.schibstedGrotesk(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PanenaraTheme.primaryGreen,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F2),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: PanenaraTheme.primaryGreen,
        elevation: 3,
        icon: const Icon(Icons.add_business_rounded, color: Colors.white),
        label: Text(
          'Lelang Hasil Tani',
          style: GoogleFonts.schibstedGrotesk(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        onPressed: _handleCreateAuctionAttempt,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [PanenaraTheme.darkGreenBg, Color(0xFF19422B)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pasar Lelang',
                        style: GoogleFonts.bricolageGrotesque(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      ValueListenableBuilder<UserRole>(
                        valueListenable: UserSession.currentRole,
                        builder: (context, role, _) {
                          if (role == UserRole.guest) return const SizedBox.shrink();
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: PanenaraTheme.goldAccent.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: PanenaraTheme.goldAccent.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              role == UserRole.petani ? 'Peran: Petani' : 'Peran: Pembeli',
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: PanenaraTheme.goldAccent,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tawar komoditas terbaik & pantau countdown secara langsung.',
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 12.5,
                      color: PanenaraTheme.textSubtle,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Search Bar aktif
                  Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, color: Colors.white.withValues(alpha: 0.75), size: 19),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchCtrl,
                            onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
                            style: GoogleFonts.schibstedGrotesk(fontSize: 13, color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Cari komoditas atau lokasi...',
                              hintStyle: GoogleFonts.schibstedGrotesk(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.65),
                              ),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Tab bar pill modern
                  Container(
                    height: 40,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      dividerColor: Colors.transparent,
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: PanenaraTheme.primaryGreen,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.white.withValues(alpha: 0.65),
                      labelStyle: GoogleFonts.schibstedGrotesk(fontSize: 11.5, fontWeight: FontWeight.bold),
                      unselectedLabelStyle: GoogleFonts.schibstedGrotesk(fontSize: 11.5),
                      tabs: const [
                        Tab(text: 'Berlangsung'),
                        Tab(text: 'Akan Datang'),
                        Tab(text: 'Selesai'),
                        Tab(text: 'Listing Saya'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Tab content
            Expanded(
              child: ValueListenableBuilder<List<Map<String, dynamic>>>(
                valueListenable: AuctionStore.auctions,
                builder: (ctx, allAuctions, _) {
                  List<Map<String, dynamic>> filterBy(bool Function(Map<String, dynamic>) pred) {
                    return allAuctions.where((item) {
                      if (!pred(item)) return false;
                      if (_searchQuery.isEmpty) return true;
                      final t = (item['title'] as String).toLowerCase();
                      final l = (item['location'] as String).toLowerCase();
                      return t.contains(_searchQuery) || l.contains(_searchQuery);
                    }).toList();
                  }

                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _buildAuctionList(filterBy((a) => a['status'] == 'Berlangsung')),
                      _buildAuctionList(filterBy((a) => a['status'] == 'Akan Datang')),
                      _buildAuctionList(filterBy((a) => a['status'] == 'Selesai')),
                      _buildAuctionList(
                        filterBy((a) => a['isOwner'] == true),
                        emptyMessage: 'Anda belum membuat listing hasil tani.\nTekan tombol "Lelang Hasil Tani" untuk mulai melelang.',
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuctionList(List<Map<String, dynamic>> items, {String? emptyMessage}) {
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.storefront_outlined, size: 48, color: Colors.grey.shade400),
              const SizedBox(height: 12),
              Text(
                emptyMessage ?? 'Belum ada lelang pada kategori ini.',
                textAlign: TextAlign.center,
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
      itemCount: items.length,
      itemBuilder: (ctx, i) => FadeSlideIn(
        delayMs: (i * 45).clamp(0, 180),
        child: _lelangCard(items[i]),
      ),
    );
  }

  Widget _lelangCard(Map<String, dynamic> data) {
    final Color statusColor = data['statusColor'] as Color;
    final String status = data['status'] as String;
    final bool isOwner = data['isOwner'] == true;
    final String countdown = AuctionStore.formatCountdown(
      data['endTime'] as DateTime,
      status,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isOwner
              ? PanenaraTheme.primaryGreen.withValues(alpha: 0.3)
              : Colors.grey.shade100,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.055),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ScaleTapCard(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _showAuctionDetailModal(data),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: data['imageFile'] != null
                        ? (kIsWeb
                            ? Image.network(
                                data['imageFile'] as String,
                                width: 58,
                                height: 58,
                                fit: BoxFit.cover,
                              )
                            : Image.file(
                                File(data['imageFile'] as String),
                                width: 58,
                                height: 58,
                                fit: BoxFit.cover,
                              ))
                        : data['image'] != null
                            ? Image.asset(
                                data['image'] as String,
                                width: 58,
                                height: 58,
                                fit: BoxFit.cover,
                              )
                            : Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: PanenaraTheme.badgeGreenBg,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  data['icon'] as IconData,
                                  color: PanenaraTheme.primaryGreen,
                                  size: 28,
                                ),
                              ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                data['title'] as String,
                                style: GoogleFonts.bricolageGrotesque(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.bold,
                                  color: PanenaraTheme.textDark,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isOwner)
                              Container(
                                margin: const EdgeInsets.only(left: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: PanenaraTheme.badgeGreenBg,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Milik Anda',
                                  style: GoogleFonts.schibstedGrotesk(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: PanenaraTheme.primaryGreen,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 12.5, color: Colors.grey.shade500),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                '${data['location']} • ${data['qty']}',
                                style: GoogleFonts.schibstedGrotesk(fontSize: 11.5, color: Colors.grey.shade500),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        if ((data['description'] as String? ?? '').trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            (data['description'] as String).trim(),
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 11.5,
                              color: Colors.grey.shade700,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          status,
                          style: GoogleFonts.schibstedGrotesk(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Strip Informasi Lengkap: Harga Awal, Harga Tertinggi, Penawar, Countdown
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7FAF7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: _infoColumn('Harga Awal', data['startPrice'] as String),
                    ),
                    Expanded(
                      flex: 5,
                      child: _infoColumn('Tertinggi', data['bid'] as String, highlight: true),
                    ),
                    Expanded(
                      flex: 3,
                      child: _infoColumn('Penawar', '${data['bidderCount']}'),
                    ),
                    Expanded(
                      flex: 4,
                      child: _infoColumn('Countdown', countdown),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Baris Tombol Aksi
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showAuctionDetailModal(data),
                      icon: const Icon(Icons.history_rounded, size: 15),
                      label: Text(
                        'Riwayat (${(data['bidHistory'] as List).length})',
                        style: GoogleFonts.schibstedGrotesk(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: PanenaraTheme.primaryGreen,
                        side: BorderSide(
                          color: PanenaraTheme.primaryGreen.withValues(alpha: 0.4),
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 36,
                      child: ElevatedButton(
                        onPressed: () {
                          if (isOwner) {
                            _showAuctionDetailModal(data);
                          } else if (status == 'Berlangsung') {
                            _handleBidAttempt(data);
                          } else if (status == 'Akan Datang') {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Pengingat lelang diaktifkan!',
                                  style: GoogleFonts.schibstedGrotesk(color: Colors.white),
                                ),
                                backgroundColor: Colors.orange.shade700,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          } else {
                            _showAuctionDetailModal(data);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isOwner
                              ? PanenaraTheme.darkGreenBg
                              : (status == 'Berlangsung'
                                  ? PanenaraTheme.primaryGreen
                                  : (status == 'Akan Datang'
                                      ? Colors.orange.shade700
                                      : Colors.grey.shade600)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 0,
                        ),
                        child: Text(
                          isOwner
                              ? 'Kelola Listing'
                              : (status == 'Berlangsung'
                                  ? 'Ajukan Penawaran'
                                  : (status == 'Akan Datang' ? 'Ingatkan Saya' : 'Lihat Hasil')),
                          style: GoogleFonts.schibstedGrotesk(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoColumn(String label, String value, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.schibstedGrotesk(fontSize: 10, color: Colors.grey.shade500),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: highlight ? PanenaraTheme.primaryGreen : PanenaraTheme.textDark,
            ),
          ),
        ),
      ],
    );
  }
}
