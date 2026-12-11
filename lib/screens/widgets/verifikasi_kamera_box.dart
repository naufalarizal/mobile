import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/panenara_theme.dart';

/// ============================================================================
/// WIDGET REUSABLE: KOTAK KAMERA & UNGGAH DOKUMEN VERIFIKASI (PETANI & PEMBELI)
/// ============================================================================
/// Mendukung pengambilan foto langsung menggunakan kamera perangkat (depan/belakang)
/// maupun pemilihan dari galeri/file, dan menampilkan pratinjau foto asli
/// menggunakan [Image.memory] agar kompatibel di Android, iOS, maupun Web.
/// ============================================================================
class VerifikasiKameraBox extends StatelessWidget {
  final Uint8List? imageBytes;
  final String? fileName;
  final String emptyTitle;
  final String emptySubtitle;
  final String readyTitle;
  final IconData emptyIcon;
  final double height;
  final bool preferFrontCamera;
  final void Function(Uint8List bytes, String fileName) onImagePicked;

  const VerifikasiKameraBox({
    super.key,
    required this.imageBytes,
    required this.fileName,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.readyTitle,
    required this.emptyIcon,
    required this.onImagePicked,
    this.height = 200,
    this.preferFrontCamera = false,
  });

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    try {
      final XFile? picked = await picker.pickImage(
        source: source,
        preferredCameraDevice:
            preferFrontCamera ? CameraDevice.front : CameraDevice.rear,
        imageQuality: 85,
        maxWidth: 1280,
      );
      if (picked == null) return;
      final Uint8List bytes = await picked.readAsBytes();
      onImagePicked(bytes, picked.name);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tidak dapat membuka ${source == ImageSource.camera ? 'kamera' : 'galeri'}. Pastikan izin kamera diaktifkan.',
            style: GoogleFonts.schibstedGrotesk(color: Colors.white),
          ),
          backgroundColor: Colors.orange.shade800,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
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
            const SizedBox(height: 16),
            Text(
              'Verifikasi Foto Dokumen',
              style: GoogleFonts.bricolageGrotesque(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: PanenaraTheme.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              preferFrontCamera
                  ? 'Gunakan kamera depan agar wajah dan e-KTP terlihat jelas.'
                  : 'Ambil foto langsung dengan kamera atau pilih file dari perangkat.',
              style: GoogleFonts.schibstedGrotesk(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: PanenaraTheme.primaryGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: PanenaraTheme.primaryGreen,
                ),
              ),
              title: Text(
                preferFrontCamera
                    ? 'Buka Kamera Depan (Selfie)'
                    : 'Buka Kamera Sekarang',
                style: GoogleFonts.schibstedGrotesk(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                'Ambil foto verifikasi secara langsung',
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(context, ImageSource.camera);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: PanenaraTheme.goldAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.photo_library_rounded,
                  color: PanenaraTheme.goldAccent,
                ),
              ),
              title: Text(
                'Pilih dari Galeri / File',
                style: GoogleFonts.schibstedGrotesk(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                'Unggah foto dokumen yang sudah tersimpan',
                style: GoogleFonts.schibstedGrotesk(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(context, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasImage = imageBytes != null;

    return GestureDetector(
      onTap: () => _showSourceSheet(context),
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: hasImage ? PanenaraTheme.primaryGreen : Colors.grey.shade300,
            width: hasImage ? 2 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: hasImage
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(
                      imageBytes!,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.1),
                            Colors.black.withValues(alpha: 0.65),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 13,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Ambil Ulang',
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 12,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF5CC07B),
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  readyTitle,
                                  style: GoogleFonts.bricolageGrotesque(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                if (fileName != null)
                                  Text(
                                    fileName!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.schibstedGrotesk(
                                      fontSize: 11,
                                      color: Colors.white70,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F2E6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      emptyIcon,
                      color: PanenaraTheme.primaryGreen,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      emptyTitle,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                        color: PanenaraTheme.textDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    emptySubtitle,
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 11.5,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
