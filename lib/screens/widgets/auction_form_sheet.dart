import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../helpers/ai_price_helper.dart';
import '../../helpers/auction_store.dart';
import '../../theme/panenara_theme.dart';
import 'foto_pertanian_picker.dart';

/// ============================================================================
/// MODAL BUAT / KELOLA LISTING LELANG HASIL TANI + AI PRICE RECOMMENDATION
/// ============================================================================
/// Dapat dipanggil dari Beranda maupun Tab Lelang untuk:
/// 1. Membuat listing lelang hasil tani baru
/// 2. Mengedit listing lelang yang sudah dibuat petani
/// 3. Menggunakan AI Price Recommendation untuk menentukan harga awal optimal
/// ============================================================================
void showAuctionFormSheet(
  BuildContext context, {
  Map<String, dynamic>? existingAuction,
  VoidCallback? onNavigateToLelang,
}) {
  final bool isEditing = existingAuction != null;
  final titleCtrl = TextEditingController(
    text: isEditing ? existingAuction['title'] as String : '',
  );
  final qtyCtrl = TextEditingController(
    text: isEditing ? existingAuction['qty'] as String : '',
  );
  final priceCtrl = TextEditingController(
    text: isEditing ? '${existingAuction['startPriceInt']}' : '',
  );
  final locationCtrl = TextEditingController(
    text: isEditing
        ? existingAuction['location'] as String
        : 'Cianjur, Jawa Barat',
  );
  final descCtrl = TextEditingController(
    text: isEditing
        ? (existingAuction['description'] as String? ?? '')
        : '',
  );

  String selectedGrade = isEditing
      ? (existingAuction['grade'] as String? ?? 'Grade A / Super')
      : 'Grade A / Super';
  int selectedDurationHours = 4;
  String? pickedFilePath;
  String? pickedAssetPath = isEditing ? existingAuction['image'] as String? : null;
  AiPriceResult? aiResult;

  final List<String> grades = ['Standar', 'Grade A / Super', 'Organik'];
  final List<int> durations = [2, 4, 12, 24];

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => StatefulBuilder(
      builder: (modalCtx, setModalState) {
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: PanenaraTheme.primaryGreen.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isEditing ? Icons.edit_note_rounded : Icons.add_business_rounded,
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
                            isEditing ? 'Edit Listing Hasil Tani' : 'Lelang Hasil Tani Anda',
                            style: GoogleFonts.bricolageGrotesque(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: PanenaraTheme.textDark,
                            ),
                          ),
                          Text(
                            'Lengkapi detail panen & gunakan AI Price Recommendation.',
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

                // 1. Nama Komoditas
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nama Komoditas (misal: Beras Cianjur, Cabai Merah)',
                    prefixIcon: const Icon(Icons.grass_rounded, size: 19),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),

                // 2. Jumlah / Stok & Grade Kualitas
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        decoration: InputDecoration(
                          labelText: 'Stok (misal: 250 Kg)',
                          prefixIcon: const Icon(Icons.scale_rounded, size: 18),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: selectedGrade,
                        decoration: InputDecoration(
                          labelText: 'Kualitas / Grade',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                        items: grades
                            .map((g) => DropdownMenuItem(
                                  value: g,
                                  child: Text(g, style: GoogleFonts.schibstedGrotesk(fontSize: 12.5)),
                                ))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setModalState(() => selectedGrade = val);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // 3. Lokasi Kebun
                TextField(
                  controller: locationCtrl,
                  decoration: InputDecoration(
                    labelText: 'Lokasi Kebun / Lahan',
                    prefixIcon: const Icon(Icons.location_on_outlined, size: 19),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 10),

                // 3b. Deskripsi & Keunggulan Hasil Panen
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  minLines: 2,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Deskripsi & Keunggulan Panen',
                    hintText:
                        'Ceritakan kualitas panen, metode tanam, kadar air, atau keunggulan produk agar pembeli & investor tertarik...',
                    hintStyle: GoogleFonts.schibstedGrotesk(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                    alignLabelWithHint: true,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 24),
                      child: Icon(Icons.description_outlined, size: 19),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),

                // 4. AI Price Recommendation Card
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEDF7F0), Color(0xFFF6FBF7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: PanenaraTheme.primaryGreen.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome_rounded,
                            color: PanenaraTheme.primaryGreen,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'AI Price Recommendation',
                              style: GoogleFonts.bricolageGrotesque(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: PanenaraTheme.textDark,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              backgroundColor: PanenaraTheme.primaryGreen,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: () {
                              final commodity = titleCtrl.text.trim().isEmpty
                                  ? 'Beras'
                                  : titleCtrl.text.trim();
                              final weight = AiPriceHelper.parseWeightKg(qtyCtrl.text);
                              final res = AiPriceHelper.recommendPrice(
                                commodity: commodity,
                                weightKg: weight,
                                grade: selectedGrade,
                                location: locationCtrl.text.trim(),
                              );
                              setModalState(() => aiResult = res);
                            },
                            icon: const Icon(Icons.analytics_outlined, size: 14),
                            label: Text(
                              'Analisis Harga',
                              style: GoogleFonts.schibstedGrotesk(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (aiResult == null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Tekan "Analisis Harga" agar AI menghitung harga awal ideal sesuai komoditas, bobot, dan grade.',
                          style: GoogleFonts.schibstedGrotesk(
                            fontSize: 11.5,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 8),
                        Text(
                          aiResult!.analysisSummary,
                          style: GoogleFonts.schibstedGrotesk(
                            fontSize: 11.5,
                            color: PanenaraTheme.textDark,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Rekomendasi Harga Awal:',
                                  style: GoogleFonts.schibstedGrotesk(
                                    fontSize: 10.5,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  AiPriceHelper.formatRupiah(aiResult!.recommendedTotal),
                                  style: GoogleFonts.bricolageGrotesque(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: PanenaraTheme.primaryGreen,
                                  ),
                                ),
                                Text(
                                  'Rentang wajar: ${AiPriceHelper.formatRupiah(aiResult!.minTotal)} - ${AiPriceHelper.formatRupiah(aiResult!.maxTotal)}',
                                  style: GoogleFonts.schibstedGrotesk(
                                    fontSize: 10,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: PanenaraTheme.goldAccent,
                                foregroundColor: PanenaraTheme.textDark,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () {
                                setModalState(() {
                                  priceCtrl.text = aiResult!.recommendedTotal.toString();
                                });
                              },
                              child: Text(
                                'Gunakan Harga',
                                style: GoogleFonts.schibstedGrotesk(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // 5. Harga Awal Lelang
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Harga Awal Lelang (Rp)',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),

                // 6. Durasi Lelang (Countdown)
                if (!isEditing) ...[
                  Text(
                    'Durasi Countdown Lelang',
                    style: GoogleFonts.schibstedGrotesk(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: PanenaraTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: durations.map((hrs) {
                      final selected = selectedDurationHours == hrs;
                      return ChoiceChip(
                        label: Text('$hrs Jam'),
                        selected: selected,
                        selectedColor: PanenaraTheme.primaryGreen,
                        labelStyle: GoogleFonts.schibstedGrotesk(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : PanenaraTheme.textDark,
                        ),
                        onSelected: (_) => setModalState(() => selectedDurationHours = hrs),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                ],

                // 7. Foto Pertanian / Hasil Tani
                if (!isEditing) ...[
                  FotoPertanianPicker(
                    initialAssetPath: pickedAssetPath,
                    onPhotoChanged: (filePath, assetPath) {
                      pickedFilePath = filePath;
                      pickedAssetPath = assetPath;
                    },
                  ),
                  const SizedBox(height: 18),
                ],

                // Tombol Simpan / Pasang
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final title = titleCtrl.text.trim();
                      final qty = qtyCtrl.text.trim();
                      final priceInt = int.tryParse(
                            priceCtrl.text.replaceAll(RegExp(r'[^0-9]'), ''),
                          ) ??
                          0;
                      final loc = locationCtrl.text.trim();

                      if (title.isEmpty || qty.isEmpty || priceInt <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Harap lengkapi nama komoditas, stok, dan harga awal yang valid.',
                              style: GoogleFonts.schibstedGrotesk(color: Colors.white),
                            ),
                            backgroundColor: Colors.red.shade700,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }

                      if (isEditing) {
                        AuctionStore.updateAuction(
                          id: existingAuction['id'] as String,
                          title: title,
                          qty: qty,
                          startPriceInt: priceInt,
                          location: loc,
                          grade: selectedGrade,
                          description: descCtrl.text.trim(),
                        );
                      } else {
                        AuctionStore.addAuction(
                          title: title,
                          qty: qty,
                          startPriceInt: priceInt,
                          location: loc,
                          grade: selectedGrade,
                          durationHours: selectedDurationHours,
                          imageFile: pickedFilePath,
                          imageAsset: pickedAssetPath,
                          description: descCtrl.text.trim(),
                        );
                      }

                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            isEditing
                                ? 'Listing "$title" berhasil diperbarui!'
                                : 'Hasil tani "$title" berhasil dilelang di pasar Panenara!',
                            style: GoogleFonts.schibstedGrotesk(color: Colors.white),
                          ),
                          backgroundColor: PanenaraTheme.primaryGreen,
                          behavior: SnackBarBehavior.floating,
                          action: onNavigateToLelang != null
                              ? SnackBarAction(
                                  label: 'Lihat Lelang',
                                  textColor: Colors.amber,
                                  onPressed: onNavigateToLelang,
                                )
                              : null,
                        ),
                      );
                    },
                    icon: Icon(
                      isEditing ? Icons.save_rounded : Icons.gavel_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    label: Text(
                      isEditing ? 'Simpan Perubahan' : 'Pasang Lelang Sekarang',
                      style: GoogleFonts.schibstedGrotesk(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: PanenaraTheme.primaryGreen,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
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
