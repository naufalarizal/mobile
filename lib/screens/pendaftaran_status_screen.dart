import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../helpers/user_session.dart';
import '../theme/panenara_theme.dart';

/// ============================================================================
/// STATUS PENDAFTARAN PETANI & PEMBELI
/// ============================================================================
/// Menyediakan 3 halaman penuh yang terpisah dan jelas:
/// 1. [RegistrationStatus.processing] : Pendaftaran sedang di proses
/// 2. [RegistrationStatus.success]    : Pendaftaran berhasil
/// 3. [RegistrationStatus.failed]     : Pendaftaran gagal
/// ============================================================================
enum RegistrationStatus { processing, success, failed }

class PendaftaranStatusScreen extends StatefulWidget {
  final UserRole targetRole;
  final bool isDocumentsComplete;
  final List<String> missingDocuments;
  final RegistrationStatus initialStatus;

  const PendaftaranStatusScreen({
    super.key,
    required this.targetRole,
    required this.isDocumentsComplete,
    this.missingDocuments = const [],
    this.initialStatus = RegistrationStatus.processing,
  });

  @override
  State<PendaftaranStatusScreen> createState() =>
      _PendaftaranStatusScreenState();
}

class _PendaftaranStatusScreenState extends State<PendaftaranStatusScreen> {
  late RegistrationStatus _status;
  Timer? _verifyTimer;

  bool get _isPetani => widget.targetRole == UserRole.petani;
  String get _roleLabel => _isPetani ? 'Petani' : 'Pembeli';
  String get _submissionCode =>
      _isPetani ? '#MITRA-PTN-202611' : '#MITRA-PBL-202611';

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    if (_status == RegistrationStatus.processing) {
      _startVerificationTimer();
    }
  }

  @override
  void dispose() {
    _verifyTimer?.cancel();
    super.dispose();
  }

  void _startVerificationTimer() {
    _verifyTimer?.cancel();
    _verifyTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      if (widget.isDocumentsComplete) {
        _setSuccess();
      } else {
        setState(() => _status = RegistrationStatus.failed);
      }
    });
  }

  void _setSuccess() {
    _verifyTimer?.cancel();
    UserSession.setRole(widget.targetRole);
    setState(() => _status = RegistrationStatus.success);
  }

  void _setFailed() {
    _verifyTimer?.cancel();
    setState(() => _status = RegistrationStatus.failed);
  }

  void _backToHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1B3C2B),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          switchInCurve: Curves.easeOutCubic,
          child: _buildCurrentView(),
        ),
      ),
    );
  }

  Widget _buildCurrentView() {
    switch (_status) {
      case RegistrationStatus.processing:
        return _buildProcessingPage();
      case RegistrationStatus.success:
        return _buildSuccessPage();
      case RegistrationStatus.failed:
        return _buildFailedPage();
    }
  }

  // ───────────────────────────────────────────────────────────────────────────
  // HALAMAN 1: PENDAFTARAN SEDANG DIPROSES
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildProcessingPage() {
    return SingleChildScrollView(
      key: const ValueKey(RegistrationStatus.processing),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: PanenaraTheme.goldAccent.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: PanenaraTheme.goldAccent.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: const Center(
              child: SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  strokeWidth: 3.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    PanenaraTheme.goldAccent,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Pendaftaran Sedang Diproses',
            textAlign: TextAlign.center,
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tim verifikator Panenara sedang memeriksa kelengkapan dokumen pendaftaran Mitra $_roleLabel Anda.',
            textAlign: TextAlign.center,
            style: GoogleFonts.schibstedGrotesk(
              fontSize: 13.5,
              color: Colors.white.withValues(alpha: 0.85),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),

          // Kartu Tahapan Proses Verifikasi
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4DC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.hourglass_top_rounded,
                        color: Color(0xFFC77A19),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status Pengajuan',
                            style: GoogleFonts.bricolageGrotesque(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: PanenaraTheme.textDark,
                            ),
                          ),
                          Text(
                            'Nomor: $_submissionCode',
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 14),
                _processStepRow(
                  Icons.credit_card_rounded,
                  'Pemeriksaan Foto e-KTP Asli',
                  'Sedang diverifikasi sistem',
                ),
                const SizedBox(height: 10),
                _processStepRow(
                  Icons.face_retouching_natural_rounded,
                  'Pencocokan Wajah Selfie & e-KTP',
                  'Dalam antrean pemeriksaan',
                ),
                const SizedBox(height: 10),
                _processStepRow(
                  Icons.description_outlined,
                  _isPetani
                      ? 'Validasi Dokumen Lahan'
                      : 'Validasi Data Pembeli / Usaha',
                  'Estimasi selesai 1-2 hari kerja',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Tombol kembali ke beranda jika tidak ingin menunggu
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: _backToHome,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Kembali ke Beranda',
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Opsi uji status (untuk memudahkan simulasi halaman berhasil/gagal)
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: _setSuccess,
                  child: Text(
                    'Simulasi Berhasil',
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 12,
                      color: const Color(0xFF8DE0A6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: TextButton(
                  onPressed: _setFailed,
                  child: Text(
                    'Simulasi Gagal',
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 12,
                      color: Colors.orange.shade200,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // HALAMAN 2: PENDAFTARAN BERHASIL
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildSuccessPage() {
    return SingleChildScrollView(
      key: const ValueKey(RegistrationStatus.success),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: const Color(0xFF2C6B46),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Colors.white,
              size: 54,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Pendaftaran Berhasil!',
            textAlign: TextAlign.center,
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Selamat! Akun Mitra $_roleLabel Panenara Anda telah terverifikasi dan aktif.',
            textAlign: TextAlign.center,
            style: GoogleFonts.schibstedGrotesk(
              fontSize: 13.5,
              color: Colors.white.withValues(alpha: 0.88),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F2E6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.verified_user_rounded,
                        color: Color(0xFF2C6B46),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Akun $_roleLabel Aktif',
                            style: GoogleFonts.bricolageGrotesque(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: PanenaraTheme.textDark,
                            ),
                          ),
                          Text(
                            'Seluruh fitur $_roleLabel sudah terbuka',
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 14),
                _infoRow('Nomor Pengajuan', _submissionCode),
                const SizedBox(height: 8),
                _infoRow('Status Berkas', 'Disetujui & Terverifikasi'),
                const SizedBox(height: 8),
                _infoRow(
                  'Hak Akses',
                  _isPetani
                      ? 'Lelang Hasil Tani & Buat Proyek'
                      : 'Marketplace, Lelang & Investasi',
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _backToHome,
              style: ElevatedButton.styleFrom(
                backgroundColor: PanenaraTheme.primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: Text(
                'Kembali ke Beranda',
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────────────────────
  // HALAMAN 3: PENDAFTARAN GAGAL
  // ───────────────────────────────────────────────────────────────────────────
  Widget _buildFailedPage() {
    final reasons = widget.missingDocuments.isNotEmpty
        ? widget.missingDocuments
        : [
            'Foto e-KTP atau selfie belum terbaca dengan jelas',
            'Data dokumen pendukung tidak sesuai atau belum lengkap',
          ];

    return SingleChildScrollView(
      key: const ValueKey(RegistrationStatus.failed),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: Colors.red.shade700,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 2.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.close_rounded,
              color: Colors.white,
              size: 54,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Pendaftaran Gagal',
            textAlign: TextAlign.center,
            style: GoogleFonts.bricolageGrotesque(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Mohon maaf, verifikasi pendaftaran Mitra $_roleLabel Anda belum dapat disetujui.',
            textAlign: TextAlign.center,
            style: GoogleFonts.schibstedGrotesk(
              fontSize: 13.5,
              color: Colors.white.withValues(alpha: 0.88),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.error_outline_rounded,
                        color: Colors.red.shade700,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Alasan Kegagalan',
                            style: GoogleFonts.bricolageGrotesque(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: PanenaraTheme.textDark,
                            ),
                          ),
                          Text(
                            'Silakan periksa kembali dokumen berikut:',
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 12),
                ...reasons.map(
                  (reason) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.cancel_rounded,
                          size: 16,
                          color: Colors.red.shade600,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            reason,
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 12.5,
                              color: PanenaraTheme.textDark,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              label: Text(
                'Perbaiki & Daftar Ulang',
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: PanenaraTheme.primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: _backToHome,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.white.withValues(alpha: 0.45)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Kembali ke Beranda',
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
  }

  Widget _processStepRow(IconData icon, String title, String subtitle) {
    return Row(
      children: [
        Icon(icon, size: 20, color: PanenaraTheme.primaryGreen),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: PanenaraTheme.textDark,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.schibstedGrotesk(
            fontSize: 12.5,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: GoogleFonts.schibstedGrotesk(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: PanenaraTheme.textDark,
            ),
          ),
        ),
      ],
    );
  }
}
