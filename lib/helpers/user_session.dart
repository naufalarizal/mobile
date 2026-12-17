import 'package:flutter/material.dart';

/// ============================================================================
/// MODUL 5: MANAJEMEN STATE PERAN PENGGUNA (ROLE-BASED ACCESS CONTROL)
/// ============================================================================
/// Enum [UserRole] merepresentasikan tipe akun pengguna:
/// - [guest]   : Pengguna baru/tamu (belum mendaftar petani/pembeli).
/// - [petani]  : Mitra petani yang berhak MELELANG hasil panen,
///               tetapi TIDAK BISA membeli/menawar lelang.
/// - [pembeli] : Akun pembeli yang berhak MENGIKUTI lelang (menawar/membeli),
///               tetapi TIDAK BISA melelang barang.
/// ============================================================================
enum UserRole { guest, petani, pembeli }

class UserSession {
  /// [ValueNotifier] mengelola state peran secara reaktif (Bab 5 Modul),
  /// sehingga perubahan peran langsung terdeteksi oleh seluruh UI tanpa restart.
  static final ValueNotifier<UserRole> currentRole =
      ValueNotifier<UserRole>(UserRole.guest);

  /// Status pengecekan peran
  static bool get isPetani => currentRole.value == UserRole.petani;
  static bool get isPembeli => currentRole.value == UserRole.pembeli;
  static bool get isGuest => currentRole.value == UserRole.guest;

  /// Pengecekan pendaftaran silang (Mutual Exclusivity)
  /// - Petani dilarang mendaftar sebagai Pembeli.
  /// - Pembeli dilarang mendaftar sebagai Petani.
  static bool get canRegisterPetani => currentRole.value != UserRole.pembeli;
  static bool get canRegisterPembeli => currentRole.value != UserRole.petani;

  /// Mengatur peran pengguna saat ini
  static void setRole(UserRole role) {
    currentRole.value = role;
  }

  /// Reset sesi peran kembali ke guest (misal saat logout)
  static void resetSession() {
    currentRole.value = UserRole.guest;
  }

  /// Label nama peran yang mudah dibaca
  static String get roleName {
    switch (currentRole.value) {
      case UserRole.petani:
        return 'Petani Terverifikasi';
      case UserRole.pembeli:
        return 'Pembeli Terverifikasi';
      case UserRole.guest:
        return 'Pengguna Umum';
    }
  }

  /// Memastikan pengguna sudah mendaftar sebagai Petani atau Pembeli
  /// sebelum melakukan transaksi/aksi. Jika masih [guest], tampilkan dialog
  /// mode lihat saja (read-only).
  static bool ensureRegistered(
    BuildContext context, {
    required String actionLabel,
  }) {
    if (!isGuest) return true;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        icon: const Icon(Icons.visibility_outlined, color: Colors.orange, size: 42),
        title: const Text(
          'Mode Lihat Saja',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Text(
          'Saat ini Anda hanya dapat melihat fitur aplikasi.\n\nSilakan daftar sebagai Petani atau Pembeli di halaman Beranda terlebih dahulu untuk dapat $actionLabel.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade700,
            height: 1.45,
          ),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF258149),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Mengerti', style: TextStyle(color: Colors.white)),
            ),
          ),
        ],
      ),
    );
    return false;
  }
}
