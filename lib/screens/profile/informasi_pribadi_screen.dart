import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../helpers/user_session.dart';
import '../../theme/panenara_theme.dart';
import 'edit_profil_screen.dart';

/// ============================================================================
/// HALAMAN INFORMASI PRIBADI (KHUSUS PEMBELI & PENGGUNA)
/// ============================================================================
class InformasiPribadiScreen extends StatelessWidget {
  const InformasiPribadiScreen({super.key});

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
          'Informasi Pribadi',
          style: GoogleFonts.bricolageGrotesque(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _infoTile(Icons.person_outline_rounded, 'Nama Lengkap', 'Budi Santoso'),
                  const Divider(height: 22),
                  _infoTile(Icons.phone_android_rounded, 'Nomor WhatsApp', '+62 812-3456-7890'),
                  const Divider(height: 22),
                  _infoTile(Icons.mail_outline_rounded, 'Email', 'budi.santoso@panenara.id'),
                  const Divider(height: 22),
                  _infoTile(
                    Icons.verified_user_outlined,
                    'Status & Peran Akun',
                    UserSession.roleName,
                  ),
                  const Divider(height: 22),
                  _infoTile(Icons.calendar_today_rounded, 'Bergabung Sejak', 'November 2026'),
                ],
              ),
            ),
            const SizedBox(height: 20),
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
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EditProfilScreen()),
                  );
                },
                icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 18),
                label: Text(
                  'Ubah Informasi Pribadi',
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
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: PanenaraTheme.badgeGreenBg,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: PanenaraTheme.primaryGreen, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 11.5,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: PanenaraTheme.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
