import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/panenara_theme.dart';

/// ============================================================================
/// HALAMAN DAFTAR FAVORIT PEMBELI (PRODUK, INVESTASI, LELANG)
/// ============================================================================
class DaftarFavoritScreen extends StatefulWidget {
  const DaftarFavoritScreen({super.key});

  @override
  State<DaftarFavoritScreen> createState() => _DaftarFavoritScreenState();
}

class _DaftarFavoritScreenState extends State<DaftarFavoritScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, String>> _favProducts = [
    {
      'title': 'Beras Pandan Wangi Cianjur',
      'subtitle': 'Poktan Sari Tani • Rp 14.500/Kg',
    },
    {
      'title': 'Cabai Merah Keriting Segar',
      'subtitle': 'Pak Slamet Riyadi • Rp 38.000/Kg',
    },
  ];

  final List<Map<String, String>> _favProjects = [
    {
      'title': 'Padi Organik Ciherang',
      'subtitle': 'Subang, Jawa Barat • ROI 14 - 16%',
    },
    {
      'title': 'Melon Golden Alisha',
      'subtitle': 'Kulon Progo • ROI 17 - 20%',
    },
  ];

  final List<Map<String, String>> _favAuctions = [
    {
      'title': 'Jagung Pipil Kering Grade A',
      'subtitle': '500 Kg • Penawaran Rp 2.750.000',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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
          'Daftar Favorit',
          style: GoogleFonts.bricolageGrotesque(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: PanenaraTheme.goldAccent,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: GoogleFonts.schibstedGrotesk(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
          ),
          tabs: const [
            Tab(text: 'Produk'),
            Tab(text: 'Investasi'),
            Tab(text: 'Lelang'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFavList(_favProducts, Icons.shopping_bag_rounded),
          _buildFavList(_favProjects, Icons.trending_up_rounded),
          _buildFavList(_favAuctions, Icons.gavel_rounded),
        ],
      ),
    );
  }

  Widget _buildFavList(List<Map<String, String>> items, IconData icon) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          'Belum ada item favorit pada kategori ini.',
          style: GoogleFonts.schibstedGrotesk(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (ctx, i) {
        final item = items[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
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
                      item['title']!,
                      style: GoogleFonts.bricolageGrotesque(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: PanenaraTheme.textDark,
                      ),
                    ),
                    Text(
                      item['subtitle']!,
                      style: GoogleFonts.schibstedGrotesk(
                        fontSize: 11.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.favorite_rounded, color: Colors.red),
                onPressed: () {
                  setState(() => items.removeAt(i));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Dihapus dari daftar favorit'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
