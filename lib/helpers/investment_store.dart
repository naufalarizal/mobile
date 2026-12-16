import 'package:flutter/material.dart';

/// ============================================================================
/// STORE INVESTASI PERTANIAN (PROYEK, INVESTOR, SKEMA BAGI HASIL & LAPORAN)
/// ============================================================================
/// Mendukung fitur Petani dan Investor:
/// - Membuat proyek investasi pertanian baru
/// - Menentukan target pendanaan & skema pembagian hasil
/// - Memantau daftar investor yang masuk
/// - Mengelola laporan perkembangan budidaya proyek secara berkala
/// ============================================================================
class InvestmentStore {
  static final ValueNotifier<int> totalPortofolio = ValueNotifier<int>(12500000);
  static final ValueNotifier<int> activeCount = ValueNotifier<int>(5);

  static final ValueNotifier<List<Map<String, dynamic>>> projects =
      ValueNotifier<List<Map<String, dynamic>>>([
    {
      'id': 'inv_1',
      'title': 'Padi Organik Ciherang',
      'category': 'Padi',
      'location': 'Subang, Jawa Barat',
      'targetAmount': 45000000,
      'collectedAmount': 32400000,
      'roi': '14 - 16%',
      'roiMid': 0.15,
      'profitShareScheme': '60% Investor : 40% Petani',
      'duration': '45 hari',
      'farmer': 'Poktan Tani Makmur Subang',
      'isOwner': false,
      'icon': Icons.grass_rounded,
      'investors': <Map<String, dynamic>>[
        {'name': 'Ahmad Fauzi', 'amount': 15000000, 'date': '12 Des 2026', 'method': 'Transfer Bank (VA)'},
        {'name': 'Siti Rahayu', 'amount': 10400000, 'date': '13 Des 2026', 'method': 'Saldo Panenara'},
        {'name': 'CV Agro Mandiri', 'amount': 7000000, 'date': '14 Des 2026', 'method': 'QRIS / E-Wallet'},
      ],
      'progressReports': <Map<String, dynamic>>[
        {
          'stage': 'Pemupukan Tahap 2',
          'description': 'Pupuk organik cair telah diaplikasikan merata di lahan seluas 2,5 Ha. Pertumbuhan anakan padi sangat baik.',
          'date': '14 Des 2026',
          'progressPercent': 65,
        },
        {
          'stage': 'Penanaman Bibit Unggul',
          'description': 'Penanaman bibit padi Ciherang bersertifikat selesai 100% dengan sistem jajar legowo.',
          'date': '25 Nov 2026',
          'progressPercent': 30,
        },
      ],
    },
    {
      'id': 'inv_2',
      'title': 'Jagung Hibrida Bisi-18',
      'category': 'Palawija',
      'location': 'Grobogan, Jawa Tengah',
      'targetAmount': 60000000,
      'collectedAmount': 28800000,
      'roi': '16 - 19%',
      'roiMid': 0.175,
      'profitShareScheme': '65% Investor : 35% Petani',
      'duration': '60 hari',
      'farmer': 'Koperasi Agro Grobogan',
      'isOwner': false,
      'icon': Icons.yard_rounded,
      'investors': <Map<String, dynamic>>[
        {'name': 'Bambang Wijaya', 'amount': 18800000, 'date': '10 Des 2026', 'method': 'Transfer Bank (VA)'},
        {'name': 'Rina Kartika', 'amount': 10000000, 'date': '11 Des 2026', 'method': 'Saldo Panenara'},
      ],
      'progressReports': <Map<String, dynamic>>[
        {
          'stage': 'Pengolahan Lahan & Pengairan',
          'description': 'Lahan seluas 3 Ha telah dibajak dan saluran irigasi siap digunakan.',
          'date': '10 Des 2026',
          'progressPercent': 25,
        },
      ],
    },
    {
      'id': 'inv_3',
      'title': 'Cabai Rawit Merah Prima',
      'category': 'Sayuran',
      'location': 'Kediri, Jawa Timur',
      'targetAmount': 30000000,
      'collectedAmount': 26400000,
      'roi': '18 - 22%',
      'roiMid': 0.20,
      'profitShareScheme': '70% Investor : 30% Petani',
      'duration': '30 hari',
      'farmer': 'Paguyuban Tani Pare',
      'isOwner': false,
      'icon': Icons.spa_rounded,
      'investors': <Map<String, dynamic>>[
        {'name': 'Hendra Kusuma', 'amount': 16400000, 'date': '08 Des 2026', 'method': 'Transfer Bank (VA)'},
        {'name': 'Dewi Lestari', 'amount': 10000000, 'date': '12 Des 2026', 'method': 'QRIS / E-Wallet'},
      ],
      'progressReports': <Map<String, dynamic>>[
        {
          'stage': 'Fase Pembungaan & Pembuahan',
          'description': 'Tanaman cabai memasuki fase generatif, bebas hama kutu kebul berkat pengendalian hayati.',
          'date': '15 Des 2026',
          'progressPercent': 80,
        },
      ],
    },
    {
      'id': 'inv_4',
      'title': 'Bawang Merah Brebes',
      'category': 'Sayuran',
      'location': 'Brebes, Jawa Tengah',
      'targetAmount': 80000000,
      'collectedAmount': 28000000,
      'roi': '20 - 25%',
      'roiMid': 0.225,
      'profitShareScheme': '60% Investor : 40% Petani',
      'duration': '75 hari',
      'farmer': 'Mitra Tani Brebes',
      'isOwner': false,
      'icon': Icons.local_florist_rounded,
      'investors': <Map<String, dynamic>>[
        {'name': 'PT Pangan Sejahtera', 'amount': 28000000, 'date': '09 Des 2026', 'method': 'Transfer Bank (VA)'},
      ],
      'progressReports': <Map<String, dynamic>>[
        {
          'stage': 'Persiapan Bedengan',
          'description': 'Pembuatan bedengan dan pemasangan mulsa plastik selesai dikerjakan.',
          'date': '09 Des 2026',
          'progressPercent': 20,
        },
      ],
    },
    {
      'id': 'inv_5',
      'title': 'Melon Golden Alisha',
      'category': 'Buah',
      'location': 'Kulon Progo, DI Yogyakarta',
      'targetAmount': 50000000,
      'collectedAmount': 31000000,
      'roi': '17 - 20%',
      'roiMid': 0.185,
      'profitShareScheme': '65% Investor : 35% Petani',
      'duration': '65 hari',
      'farmer': 'Greenhouse Tani Sejahtera',
      'isOwner': false,
      'icon': Icons.eco_rounded,
      'investors': <Map<String, dynamic>>[
        {'name': 'Yusuf Pratama', 'amount': 21000000, 'date': '11 Des 2026', 'method': 'Saldo Panenara'},
        {'name': 'Nadia Putri', 'amount': 10000000, 'date': '13 Des 2026', 'method': 'QRIS / E-Wallet'},
      ],
      'progressReports': <Map<String, dynamic>>[
        {
          'stage': 'Penyerbukan Greenhouse',
          'description': 'Buah melon mulai terbentuk seragam di 4 unit greenhouse dengan irigasi tetes otomatis.',
          'date': '15 Des 2026',
          'progressPercent': 55,
        },
      ],
    },
    {
      'id': 'inv_6',
      'title': 'Kedelai Non-GMO Organik',
      'category': 'Palawija',
      'location': 'Ngawi, Jawa Timur',
      'targetAmount': 55000000,
      'collectedAmount': 33550000,
      'roi': '15 - 18%',
      'roiMid': 0.165,
      'profitShareScheme': '60% Investor : 40% Petani',
      'duration': '90 hari',
      'farmer': 'Poktan Sumber Rezeki',
      'isOwner': false,
      'icon': Icons.eco_rounded,
      'investors': <Map<String, dynamic>>[
        {'name': 'Koperasi Susu Kedelai', 'amount': 33550000, 'date': '07 Des 2026', 'method': 'Transfer Bank (VA)'},
      ],
      'progressReports': <Map<String, dynamic>>[
        {
          'stage': 'Perawatan Vegetatif',
          'description': 'Tanaman kedelai tumbuh subur pada usia 30 hari setelah tanam.',
          'date': '12 Des 2026',
          'progressPercent': 45,
        },
      ],
    },
  ]);

  static IconData _iconForCategory(String category) {
    switch (category) {
      case 'Padi':
        return Icons.grass_rounded;
      case 'Sayuran':
        return Icons.spa_rounded;
      case 'Buah':
        return Icons.eco_rounded;
      case 'Palawija':
      default:
        return Icons.yard_rounded;
    }
  }

  static void addProject({
    required String title,
    required String category,
    required String location,
    required int targetAmount,
    required String profitShareScheme,
    required String roi,
    required double roiMid,
    required String duration,
    String farmer = 'Budi Santoso (Anda)',
  }) {
    final updated = List<Map<String, dynamic>>.from(projects.value);
    updated.insert(0, {
      'id': 'inv_${DateTime.now().millisecondsSinceEpoch}',
      'title': title,
      'category': category,
      'location': location.isEmpty ? 'Jawa Barat' : location,
      'targetAmount': targetAmount,
      'collectedAmount': 0,
      'roi': roi,
      'roiMid': roiMid,
      'profitShareScheme': profitShareScheme,
      'duration': duration,
      'farmer': farmer,
      'isOwner': true,
      'icon': _iconForCategory(category),
      'investors': <Map<String, dynamic>>[],
      'progressReports': <Map<String, dynamic>>[
        {
          'stage': 'Proyek Dibuka untuk Pendanaan',
          'description': 'Proposal budidaya dan rencana anggaran biaya telah diverifikasi Panenara.',
          'date': 'Hari ini',
          'progressPercent': 5,
        },
      ],
    });
    projects.value = updated;
  }

  static void fundProject({
    required String projectId,
    required String investorName,
    required int amount,
    required String method,
  }) {
    final updated = List<Map<String, dynamic>>.from(projects.value);
    final idx = updated.indexWhere((p) => p['id'] == projectId);
    if (idx == -1) return;

    final item = Map<String, dynamic>.from(updated[idx]);
    final target = item['targetAmount'] as int;
    final collected = item['collectedAmount'] as int;
    item['collectedAmount'] = (collected + amount).clamp(0, target);

    final investors = List<Map<String, dynamic>>.from(
      item['investors'] as List<dynamic>,
    );
    investors.insert(0, {
      'name': investorName,
      'amount': amount,
      'date': 'Hari ini',
      'method': method,
    });
    item['investors'] = investors;

    updated[idx] = item;
    projects.value = updated;

    totalPortofolio.value += amount;
    activeCount.value += 1;
  }

  static void addProgressReport({
    required String projectId,
    required String stage,
    required String description,
    required int progressPercent,
  }) {
    final updated = List<Map<String, dynamic>>.from(projects.value);
    final idx = updated.indexWhere((p) => p['id'] == projectId);
    if (idx == -1) return;

    final item = Map<String, dynamic>.from(updated[idx]);
    final reports = List<Map<String, dynamic>>.from(
      item['progressReports'] as List<dynamic>,
    );
    reports.insert(0, {
      'stage': stage,
      'description': description,
      'date': 'Hari ini',
      'progressPercent': progressPercent.clamp(0, 100),
    });
    item['progressReports'] = reports;

    updated[idx] = item;
    projects.value = updated;
  }
}
