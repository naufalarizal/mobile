import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/panenara_theme.dart';
import 'widgets/panenara_ui.dart';
import 'beranda_tab.dart';
import 'lelang_tab.dart';
import 'investasi_tab.dart';
import 'profil_tab.dart';

/// ============================================================================
/// MODUL 4 & 5: STRUKTUR UTAMA DAN NAVIGASI APLIKASI (SCAFFOLD & NAVBAR)
/// ============================================================================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late final PageController _pageController;
  late final List<Widget> _tabs;

  final List<PanenaraNavItem> _navItems = const [
    PanenaraNavItem(
      label: 'Beranda',
      inactiveIcon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    PanenaraNavItem(
      label: 'Lelang',
      inactiveIcon: Icons.gavel_outlined,
      activeIcon: Icons.gavel_rounded,
    ),
    PanenaraNavItem(
      label: 'Investasi',
      inactiveIcon: Icons.analytics_outlined,
      activeIcon: Icons.analytics_rounded,
    ),
    PanenaraNavItem(
      label: 'Profil',
      inactiveIcon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
    _tabs = [
      BerandaTab(onNavigateTab: _onTabTapped),
      const LelangTab(),
      const InvestasiTab(),
      const ProfilTab(),
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _showNotificationsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(
          PanenaraTheme.space24,
          PanenaraTheme.space16,
          PanenaraTheme.space24,
          PanenaraTheme.space24,
        ),
        decoration: const BoxDecoration(
          color: PanenaraTheme.surfaceWhite,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(PanenaraTheme.cardRadius),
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
                  color: PanenaraTheme.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: PanenaraTheme.space16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Notifikasi', style: PanenaraTheme.headlineMedium),
                const PanenaraBadge(label: 'Terbaru'),
              ],
            ),
            const SizedBox(height: PanenaraTheme.space16),
            _notifItem(
              icon: Icons.gavel_rounded,
              title: 'Lelang Beras Premium Cianjur Aktif',
              subtitle: 'Penawaran tertinggi saat ini Rp 3.200.000.',
              time: 'Baru saja',
            ),
            const SizedBox(height: PanenaraTheme.space8),
            _notifItem(
              icon: Icons.eco_rounded,
              title: 'Laporan Proyek Padi Organik Ciherang',
              subtitle: 'Pemupukan tahap 2 telah selesai di lahan 2,5 Ha.',
              time: '2 jam lalu',
            ),
            const SizedBox(height: PanenaraTheme.space16),
            PanenaraButton(
              label: 'Tutup',
              variant: PanenaraButtonVariant.outlined,
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notifItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
  }) {
    return Container(
      padding: const EdgeInsets.all(PanenaraTheme.space16),
      decoration: BoxDecoration(
        color: PanenaraTheme.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PanenaraTheme.borderSubtle),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: PanenaraTheme.lightMint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: PanenaraTheme.primaryGreen, size: 20),
          ),
          const SizedBox(width: PanenaraTheme.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: PanenaraTheme.titleSmall),
                const SizedBox(height: 2),
                Text(subtitle, style: PanenaraTheme.bodyMuted),
                const SizedBox(height: 4),
                Text(time, style: PanenaraTheme.labelSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: PanenaraTheme.scaffoldBg,
        appBar: PanenaraAppBar(
          onNotificationTap: _showNotificationsSheet,
        ),
        body: PageView(
          controller: _pageController,
          physics: const BouncingScrollPhysics(),
          onPageChanged: (index) {
            setState(() => _currentIndex = index);
          },
          children: _tabs,
        ),
        bottomNavigationBar: PanenaraBottomNav(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          items: _navItems,
        ),
      ),
    );
  }
}
