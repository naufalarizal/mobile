import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'widgets/panenara_widgets.dart';
import 'register_password_screen.dart';

enum OtpChannel { whatsapp, email }

/// ============================================================================
/// HALAMAN VERIFIKASI OTP PENDAFTARAN (WHATSAPP / EMAIL)
/// ============================================================================
class RegisterOtpScreen extends StatefulWidget {
  final OtpChannel channel;
  final String target;

  const RegisterOtpScreen({
    super.key,
    required this.channel,
    required this.target,
  });

  @override
  State<RegisterOtpScreen> createState() => _RegisterOtpScreenState();
}

class _RegisterOtpScreenState extends State<RegisterOtpScreen> {
  final List<TextEditingController> _otpControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  late String _generatedOtp;
  int _secondsLeft = 60;
  Timer? _timer;
  bool _isVerifying = false;

  bool get _isWhatsApp => widget.channel == OtpChannel.whatsapp;

  @override
  void initState() {
    super.initState();
    _generateAndSendOtp();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _generateAndSendOtp() {
    final rnd = Random();
    _generatedOtp =
        List.generate(6, (_) => rnd.nextInt(10).toString()).join();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _showSnackbar(
        'Kode OTP ${_isWhatsApp ? 'WhatsApp' : 'Email'} Anda: $_generatedOtp',
      );
    });
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _verifyOtp() async {
    final entered = _otpControllers.map((c) => c.text.trim()).join();
    if (entered.length < 6) {
      _showSnackbar('Silakan masukkan 6 digit kode OTP.');
      return;
    }

    if (entered != _generatedOtp) {
      _showSnackbar('Kode OTP tidak sesuai. Cek notifikasi kode Anda: $_generatedOtp');
      return;
    }

    setState(() => _isVerifying = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _isVerifying = false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => RegisterPasswordScreen(
          channel: widget.channel,
          target: widget.target,
        ),
      ),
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

            // Badge Channel Pengiriman
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isWhatsApp ? Icons.chat_rounded : Icons.mark_email_read_outlined,
                    size: 15,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _isWhatsApp ? 'Dikirim via WhatsApp' : 'Dikirim via Email',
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
              'Verifikasi Kode OTP',
              style: GoogleFonts.bricolageGrotesque(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _isWhatsApp
                  ? 'Masukkan 6 digit kode OTP yang telah kami kirimkan melalui WhatsApp ke nomor ${widget.target}.'
                  : 'Masukkan 6 digit kode OTP yang telah kami kirimkan melalui Email ke ${widget.target}.',
              style: GoogleFonts.schibstedGrotesk(
                fontSize: 13,
                color: const Color(0xFFE6EFE3).withValues(alpha: 0.9),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 26),

            // 6 Kotak Input OTP
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) {
                return SizedBox(
                  width: 46,
                  height: 54,
                  child: TextField(
                    controller: _otpControllers[index],
                    focusNode: _focusNodes[index],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 1,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: GoogleFonts.bricolageGrotesque(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.22),
                      contentPadding: EdgeInsets.zero,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.white.withValues(alpha: 0.4),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.white,
                          width: 2,
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      if (value.isNotEmpty && index < 5) {
                        _focusNodes[index + 1].requestFocus();
                      } else if (value.isEmpty && index > 0) {
                        _focusNodes[index - 1].requestFocus();
                      }
                    },
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),

            // Info Demo OTP agar mudah diuji
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 16, color: Colors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Kode OTP (${_isWhatsApp ? 'WA' : 'Email'}): $_generatedOtp',
                      style: GoogleFonts.schibstedGrotesk(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      for (int i = 0; i < 6; i++) {
                        _otpControllers[i].text = _generatedOtp[i];
                      }
                    },
                    child: Text(
                      'Isi Otomatis',
                      style: GoogleFonts.schibstedGrotesk(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF8DE0A6),
                        decoration: TextDecoration.underline,
                        decorationColor: const Color(0xFF8DE0A6),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            PanenaraPrimaryButton(
              text: 'Verifikasi OTP',
              isLoading: _isVerifying,
              onPressed: _verifyOtp,
            ),
            const SizedBox(height: 18),

            Center(
              child: _secondsLeft > 0
                  ? Text(
                      'Kirim ulang kode dalam $_secondsLeft detik',
                      style: GoogleFonts.schibstedGrotesk(
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    )
                  : GestureDetector(
                      onTap: () {
                        _generateAndSendOtp();
                        _startCountdown();
                      },
                      child: Text(
                        'Kirim Ulang Kode OTP',
                        style: GoogleFonts.schibstedGrotesk(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          decoration: TextDecoration.underline,
                          decorationColor: Colors.white,
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
