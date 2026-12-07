import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/panenara_theme.dart';

/// ============================================================================
/// WIDGET REUSABLE: PEMILIH FOTO PERTANIAN / HASIL TANI
/// ============================================================================
/// Digunakan pada form "Lelang Hasil Tani" (baik dari Beranda maupun Tab Lelang)
/// agar petani dapat melampirkan foto lahan atau komoditas panen dari:
/// 1. Kamera langsung
/// 2. Galeri perangkat
/// 3. Contoh foto komoditas bawaan aplikasi
/// ============================================================================
class FotoPertanianPicker extends StatefulWidget {
  final String? initialFilePath;
  final String? initialAssetPath;
  final void Function(String? filePath, String? assetPath) onPhotoChanged;

  const FotoPertanianPicker({
    super.key,
    this.initialFilePath,
    this.initialAssetPath,
    required this.onPhotoChanged,
  });

  @override
  State<FotoPertanianPicker> createState() => _FotoPertanianPickerState();
}

class _FotoPertanianPickerState extends State<FotoPertanianPicker> {
  final ImagePicker _picker = ImagePicker();
  String? _filePath;
  String? _assetPath;

  static const List<Map<String, String>> _samplePhotos = [
    {
      'label': 'Padi / Beras',
      'path': 'assets/images/commodity_beras.jpg',
    },
    {
      'label': 'Cabai Merah',
      'path': 'assets/images/commodity_cabai.jpg',
    },
    {
      'label': 'Jagung Pipil',
      'path': 'assets/images/commodity_jagung.jpg',
    },
  ];

  @override
  void initState() {
    super.initState();
    _filePath = widget.initialFilePath;
    _assetPath = widget.initialAssetPath;
  }

  Future<void> _pickFromDevice(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1280,
      );
      if (picked != null && mounted) {
        setState(() {
          _filePath = picked.path;
          _assetPath = null;
        });
        widget.onPhotoChanged(_filePath, null);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal mengakses ${source == ImageSource.camera ? 'kamera' : 'galeri'}. Pastikan izin diberikan.',
            style: GoogleFonts.schibstedGrotesk(color: Colors.white),
          ),
          backgroundColor: Colors.orange.shade800,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _selectSampleAsset(String path) {
    setState(() {
      _assetPath = path;
      _filePath = null;
    });
    widget.onPhotoChanged(null, _assetPath);
  }

  void _clearPhoto() {
    setState(() {
      _filePath = null;
      _assetPath = null;
    });
    widget.onPhotoChanged(null, null);
  }

  void _showPickerOptions() {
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
              'Unggah Foto Pertanian',
              style: GoogleFonts.bricolageGrotesque(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: PanenaraTheme.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Tampilkan kondisi lahan atau hasil panen agar pembeli lebih yakin menawar.',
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
                child: const Icon(Icons.camera_alt_rounded, color: PanenaraTheme.primaryGreen),
              ),
              title: Text(
                'Ambil Foto dengan Kamera',
                style: GoogleFonts.schibstedGrotesk(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              subtitle: Text(
                'Potret langsung hasil panen atau kebun Anda',
                style: GoogleFonts.schibstedGrotesk(fontSize: 12, color: Colors.grey.shade600),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickFromDevice(ImageSource.camera);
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
                child: const Icon(Icons.photo_library_rounded, color: PanenaraTheme.goldAccent),
              ),
              title: Text(
                'Pilih dari Galeri HP',
                style: GoogleFonts.schibstedGrotesk(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              subtitle: Text(
                'Gunakan foto pertanian yang sudah tersimpan',
                style: GoogleFonts.schibstedGrotesk(fontSize: 12, color: Colors.grey.shade600),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _pickFromDevice(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 10),
            Text(
              'Atau pilih contoh foto komoditas:',
              style: GoogleFonts.schibstedGrotesk(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: _samplePhotos.map((sample) {
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      _selectSampleAsset(sample['path']!);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              sample['path']!,
                              height: 56,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            sample['label']!,
                            style: GoogleFonts.schibstedGrotesk(
                              fontSize: 10.5,
                              color: PanenaraTheme.textDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasPhoto = _filePath != null || _assetPath != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Foto Hasil Tani / Lahan Pertanian',
          style: GoogleFonts.schibstedGrotesk(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: PanenaraTheme.textDark,
          ),
        ),
        const SizedBox(height: 6),
        if (!hasPhoto)
          InkWell(
            onTap: _showPickerOptions,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFFF7FAF7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: PanenaraTheme.primaryGreen.withValues(alpha: 0.4),
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: PanenaraTheme.primaryGreen.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_a_photo_rounded,
                      color: PanenaraTheme.primaryGreen,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tambah Foto Pertanian',
                          style: GoogleFonts.schibstedGrotesk(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: PanenaraTheme.primaryGreen,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Ketuk untuk ambil dari kamera atau galeri',
                          style: GoogleFonts.schibstedGrotesk(
                            fontSize: 11.5,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: Colors.grey.shade500),
                ],
              ),
            ),
          )
        else
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _filePath != null
                    ? Image.file(
                        File(_filePath!),
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                      )
                    : Image.asset(
                        _assetPath!,
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
              ),
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_rounded, color: Color(0xFF5CC07B), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Foto Terlampir',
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
                top: 8,
                right: 8,
                child: Row(
                  children: [
                    _actionBadge(
                      icon: Icons.edit_rounded,
                      label: 'Ganti',
                      onTap: _showPickerOptions,
                    ),
                    const SizedBox(width: 6),
                    _actionBadge(
                      icon: Icons.delete_outline_rounded,
                      label: 'Hapus',
                      onTap: _clearPhoto,
                      isDanger: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _actionBadge({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDanger = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: isDanger ? Colors.red.shade600 : Colors.black.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: Colors.white),
            const SizedBox(width: 4),
            Text(
              label,
              style: GoogleFonts.schibstedGrotesk(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
