import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_screen.dart';
import 'register_otp_screen.dart';
import 'widgets/panenara_widgets.dart';

/// ============================================================================
/// HALAMAN BUAT KATA SANDI SETELAH VERIFIKASI OTP (WA / GOOGLE EMAIL)
/// ============================================================================
class RegisterPasswordScreen extends StatefulWidget {
  final OtpChannel channel;
  final String target;

  const RegisterPasswordScreen({
    super.key,
    required this.channel,
    required this.target,
  });

  @override
  State<RegisterPasswordScreen> createState() => _RegisterPasswordScreenState();
}

class _RegisterPasswordScreenState extends State<RegisterPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _handleSavePassword() async {
    final pw = _passwordController.text.trim();
    final confirm = _confirmController.text.trim();

    if (pw.length < 6) {
      _showSnackbar('Kata sandi minimal 6 karakter.');
      return;
    }
    if (pw != confirm) {
      _showSnackbar('Konfirmasi kata sandi tidak cocok.');
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Akun berhasil dibuat! Selamat datang di Panenara.',
          style: GoogleFonts.schibstedGrotesk(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF258149),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.schibstedGrotesk(color: Colors.white, fontSize: 13),
        ),
        backgroundColor: const Color(0xFF1E3C2A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isWa = widget.channel == OtpChannel.whatsapp;

    return PanenaraAuthScaffold(
      backgroundImage: 'assets/images/bg_register.jpg',
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                PanenaraBackButton(),
                PanenaraBrandLogo(iconSize: 24, fontSize: 20),
              ],
            ),
            const SizedBox(height: 28),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF258149).withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle_rounded, size: 15, color: Colors.white),
                  const SizedBox(width: 6),
                  Text(
                    isWa
                        ? 'WhatsApp Terverifikasi (${widget.target})'
                        : 'Email Terverifikasi (${widget.target})',
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            Text(
              'Buat Kata Sandi',
              style: GoogleFonts.bricolageGrotesque(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Lengkapi pendaftaran Anda dengan membuat kata sandi yang aman untuk masuk ke Panenara.',
              style: GoogleFonts.schibstedGrotesk(
                fontSize: 13,
                color: const Color(0xFFE6EFE3).withValues(alpha: 0.9),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Kata Sandi',
              style: GoogleFonts.schibstedGrotesk(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            PanenaraInputField(
              controller: _passwordController,
              hintText: 'Minimal 6 karakter',
              obscureText: _obscurePassword,
              prefixIcon: const Icon(
                Icons.lock_outline_rounded,
                color: Colors.white70,
                size: 20,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: Colors.white70,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              'Konfirmasi Kata Sandi',
              style: GoogleFonts.schibstedGrotesk(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            PanenaraInputField(
              controller: _confirmController,
              hintText: 'Ulangi kata sandi Anda',
              obscureText: _obscureConfirm,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _handleSavePassword(),
              prefixIcon: const Icon(
                Icons.lock_reset_rounded,
                color: Colors.white70,
                size: 20,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: Colors.white70,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            const SizedBox(height: 24),

            PanenaraPrimaryButton(
              text: 'Simpan & Selesaikan Pendaftaran',
              isLoading: _isLoading,
              onPressed: _handleSavePassword,
            ),
          ],
        ),
      ),
    );
  }
}
