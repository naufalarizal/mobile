import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../theme/panenara_theme.dart';
import '../helpers/dummy_data_helper.dart';
import '../helpers/user_session.dart';
import 'daftar_petani_screen.dart';
import 'daftar_pembeli_screen.dart';
import 'widgets/auction_form_sheet.dart';
import 'widgets/panenara_animated_widgets.dart';
import 'widgets/panenara_ui.dart';

/// ============================================================================
/// BERANDA TAB — PANENARA DESIGN SYSTEM
/// ============================================================================
/// Menampilkan:
/// - Hero header adaptif berdasarkan peran (Tamu / Petani / Pembeli)
/// - Lelang Berlangsung dengan Hero transition ke halaman detail
/// - Proyek Panen Tayang dengan AnimatedProgressBar
/// - Berita & Tips Tani
/// ============================================================================
class BerandaTab extends StatefulWidget {
  final Function(int)? onNavigateTab;

  const BerandaTab({super.key, this.onNavigateTab});

  @override
  State<BerandaTab> createState() => _BerandaTabState();
}

class _BerandaTabState extends State<BerandaTab> {
  bool _isRefreshing = false;

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);
    await Future.delayed(const Duration(milliseconds: 550));
    if (mounted) {
      setState(() => _isRefreshing = false);
    }
  }

  void _openDetailLelang(
    BuildContext context, {
    required String heroTag,
    required String title,
    required String weight,
    required String currentBid,
    required String startPrice,
    required String timeLeft,
    required String location,
    required String seller,
    String? imagePath,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _BerandaLelangDetailScreen(
          heroTag: heroTag,
          title: title,
          weight: weight,
          currentBid: currentBid,
          startPrice: startPrice,
          timeLeft: timeLeft,
          location: location,
          seller: seller,
          imagePath: imagePath,
          onOpenAuctionTab: () {
            Navigator.pop(context);
            widget.onNavigateTab?.call(1);
          },
          onBidTap: () => _handleBidAttempt(context, title, currentBid),
        ),
      ),
    );
  }

  /// Memungkinkan Pembeli maupun Petani terdaftar mengikuti lelang pengguna lain.
  void _handleBidAttempt(BuildContext context, String title, String currentBid) {
    if (!UserSession.ensureRegistered(
      context,
      actionLabel: 'mengajukan penawaran lelang',
    )) {
      return;
    }
    _showBidDialog(context, title, currentBid);
  }

  void _showBidDialog(BuildContext context, String title, String currentBid) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PanenaraTheme.cardRadius),
        ),
        title: Text('Ajukan Penawaran', style: PanenaraTheme.headlineMedium),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: PanenaraTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              'Tawaran saat ini: $currentBid',
              style: PanenaraTheme.bodyMuted,
            ),
            const SizedBox(height: PanenaraTheme.space16),
            PanenaraTextField(
              controller: controller,
              label: 'Nominal Tawaran',
              hint: 'Masukkan nominal tawaran Anda',
              prefixText: 'Rp ',
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Batal', style: PanenaraTheme.bodyMuted),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: PanenaraTheme.primaryGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(PanenaraTheme.buttonRadius),
              ),
              elevation: 0,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              showPanenaraSuccessDialog(
                context,
                title: 'Tawaran Diajukan!',
                subtitle: 'Penawaran Anda untuk "$title" telah dikirim ke bursa lelang.',
              );
            },
            child: Text('Kirim Tawaran', style: PanenaraTheme.buttonText),
          ),
        ],
      ),
    );
  }

  void _showCreateAuctionModal(BuildContext context) {
    showAuctionFormSheet(
      context,
      onNavigateToLelang: () => widget.onNavigateTab?.call(1),
    );
  }

  Widget _buildRoleCard({
    required BuildContext context,
    required UserRole currentRole,
    required bool isPetaniCard,
  }) {
    late final IconData icon;
    late final Color iconColor;
    late final Color iconBgColor;
    late final String title;
    late final String subtitle;
    late final VoidCallback onTap;

    if (isPetaniCard) {
      if (currentRole == UserRole.petani) {
        icon = PhosphorIconsFill.tractor;
        iconColor = PanenaraTheme.primaryGreen;
        iconBgColor = PanenaraTheme.lightMint;
        title = 'Lelang Hasil Tani';
        subtitle = 'Pasang komoditas panen Anda';
        onTap = () => _showCreateAuctionModal(context);
      } else {
        icon = PhosphorIconsFill.tractor;
        iconColor = PanenaraTheme.primaryGreen;
        iconBgColor = PanenaraTheme.lightMint;
        title = 'Daftar sebagai\nPetani';
        subtitle = 'Jual hasil panen';
        onTap = () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const DaftarPetaniScreen()),
          );
        };
      }
    } else {
      if (currentRole == UserRole.pembeli) {
        icon = PhosphorIconsFill.shoppingBag;
        iconColor = PanenaraTheme.goldAccent;
        iconBgColor = const Color(0xFFFFF4E0);
        title = 'Ikuti Lelang Komoditas';
        subtitle = 'Tawar lelang aktif sekarang';
        onTap = () => widget.onNavigateTab?.call(1);
      } else {
        icon = PhosphorIconsFill.shoppingBag;
        iconColor = PanenaraTheme.goldAccent;
        iconBgColor = const Color(0xFFFFF4E0);
        title = 'Daftar sebagai\nPembeli';
        subtitle = 'Ikuti lelang komoditas';
        onTap = () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const DaftarPembeliScreen()),
          );
        };
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: PanenaraTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(PanenaraTheme.cardRadius),
        boxShadow: PanenaraTheme.heroShadow,
      ),
      child: ScaleTapCard(
        borderRadius: BorderRadius.circular(PanenaraTheme.cardRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: PanenaraTheme.space16,
            horizontal: PanenaraTheme.space16,
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 26),
              ),
              const SizedBox(height: PanenaraTheme.space8),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: PanenaraTheme.titleSmall.copyWith(height: 1.25),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: PanenaraTheme.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PanenaraTheme.scaffoldBg,
      body: SafeArea(
        child: RefreshIndicator(
          color: PanenaraTheme.primaryGreen,
          backgroundColor: PanenaraTheme.surfaceWhite,
          onRefresh: _handleRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Top Dark Green Hero (Reaktif terhadap UserRole) ────────
                ValueListenableBuilder<UserRole>(
                  valueListenable: UserSession.currentRole,
                  builder: (context, currentRole, _) {
                    final String greetingTitle;
                    final String greetingSubtitle;
                    switch (currentRole) {
                      case UserRole.petani:
                        greetingTitle = 'Halo, Mitra Petani! 🌾';
                        greetingSubtitle =
                            'Pasang dan kelola lelang hasil panen Anda langsung.';
                        break;
                      case UserRole.pembeli:
                        greetingTitle = 'Halo, Mitra Pembeli! 🛒';
                        greetingSubtitle =
                            'Temukan dan ikuti lelang komoditas panen berkualitas.';
                        break;
                      case UserRole.guest:
                        greetingTitle = 'Selamat datang di Panenara! 👋';
                        greetingSubtitle =
                            'Hasil panen berkualitas dengan harga yang adil.';
                        break;
                    }

                    return Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: PanenaraTheme.heroGradient,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(28),
                          bottomRight: Radius.circular(28),
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -28,
                            top: -24,
                            child: Container(
                              width: 130,
                              height: 130,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.05),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              PanenaraTheme.space24,
                              PanenaraTheme.space16,
                              PanenaraTheme.space24,
                              PanenaraTheme.space24,
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 280),
                              switchInCurve: Curves.easeOutCubic,
                              child: Column(
                                key: ValueKey(currentRole),
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    greetingTitle,
                                    style: PanenaraTheme.headlineMedium.copyWith(
                                      color: PanenaraTheme.textWhite,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    greetingSubtitle,
                                    style: PanenaraTheme.subtitle,
                                  ),
                                  const SizedBox(height: PanenaraTheme.space16),
                                  if (currentRole == UserRole.guest)
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildRoleCard(
                                            context: context,
                                            currentRole: currentRole,
                                            isPetaniCard: true,
                                          ),
                                        ),
                                        const SizedBox(width: PanenaraTheme.space16),
                                        Expanded(
                                          child: _buildRoleCard(
                                            context: context,
                                            currentRole: currentRole,
                                            isPetaniCard: false,
                                          ),
                                        ),
                                      ],
                                    )
                                  else
                                    SizedBox(
                                      width: double.infinity,
                                      child: _buildRoleCard(
                                        context: context,
                                        currentRole: currentRole,
                                        isPetaniCard: currentRole == UserRole.petani,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: PanenaraTheme.space24),

                // ── Lelang Berlangsung ─────────────────────────────────────
                _sectionHeader(
                  'Lelang Berlangsung',
                  'Lihat Semua',
                  onAction: () => widget.onNavigateTab?.call(1),
                ),
                const SizedBox(height: PanenaraTheme.space8),

                if (_isRefreshing)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PanenaraTheme.space24,
                    ),
                    child: Row(
                      children: const [
                        Expanded(child: PanenaraSkeletonBox(height: 220, radius: 20)),
                        SizedBox(width: PanenaraTheme.space16),
                        Expanded(child: PanenaraSkeletonBox(height: 220, radius: 20)),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    height: 256,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: PanenaraTheme.space24,
                        vertical: 4,
                      ),
                      children: DummyDataHelper.getLelangBerlangsungList()
                          .asMap()
                          .entries
                          .map((entry) {
                        final idx = entry.key;
                        final item = entry.value;
                        return _auctionCard(
                          context,
                          heroTag: 'beranda_auction_${item.id}',
                          delayMs: idx * 60,
                          title: item.title,
                          weight: item.weight,
                          currentBid: item.currentBid,
                          startPrice: item.startPrice,
                          timeLeft: item.timeLeft,
                          timerColor: item.themeColor,
                          location: item.location,
                          seller: item.seller,
                          imagePath: item.imagePath,
                        );
                      }).toList(),
                    ),
                  ),

                const SizedBox(height: PanenaraTheme.space24),

                // ── Proyek Panen Tayang ────────────────────────────────────
                _sectionHeader(
                  'Proyek Panen Tayang',
                  'Lihat Semua',
                  onAction: () => widget.onNavigateTab?.call(2),
                ),
                const SizedBox(height: PanenaraTheme.space8),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PanenaraTheme.space24,
                  ),
                  child: Column(
                    children: DummyDataHelper.getProyekPanenList()
                        .asMap()
                        .entries
                        .map((entry) {
                      final idx = entry.key;
                      final item = entry.value;
                      return FadeSlideIn(
                        delayMs: idx * 60,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            bottom: PanenaraTheme.space16,
                          ),
                          child: _projectCard(
                            context,
                            item.title,
                            item.location,
                            item.targetDana,
                            item.progress,
                            item.progressPercentage,
                            item.roiRange,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: PanenaraTheme.space8),

                // ── Berita & Tips Tani ─────────────────────────────────────
                _sectionHeader('Berita & Tips Tani', 'Info Tani'),
                const SizedBox(height: PanenaraTheme.space8),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PanenaraTheme.space24,
                  ),
                  child: Column(
                    children: [
                      _newsCard(
                        context,
                        '🌾 Harga Gabah Naik 12% Memasuki Musim Panen',
                        '2 jam lalu',
                        'Kementan mencatat kenaikan harga gabah kering pungut (GKP) di tingkat petani seiring meningkatnya permintaan beras premium di pasar lelang.',
                      ),
                      const SizedBox(height: PanenaraTheme.space16),
                      _newsCard(
                        context,
                        '💧 Teknik Irigasi Tetes untuk Cabai agar Hasil Optimal',
                        '5 jam lalu',
                        'Irigasi tetes terbukti meningkatkan efisiensi air hingga 40% dan produktivitas panen cabai rawit merah secara signifikan di musim kemarau.',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: PanenaraTheme.space32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, String action, {VoidCallback? onAction}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PanenaraTheme.space24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(title, style: PanenaraTheme.titleMedium),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(PanenaraTheme.chipRadius),
            onTap: onAction,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: PanenaraTheme.lightMint,
                borderRadius: BorderRadius.circular(PanenaraTheme.chipRadius),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    action,
                    style: PanenaraTheme.labelSmall.copyWith(
                      color: PanenaraTheme.primaryGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (onAction != null) ...[
                    const SizedBox(width: 4),
                    Icon(
                      PhosphorIconsBold.caretRight,
                      size: 11,
                      color: PanenaraTheme.primaryGreen,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _auctionCard(
    BuildContext context, {
    required String heroTag,
    required int delayMs,
    required String title,
    required String weight,
    required String currentBid,
    required String startPrice,
    required String timeLeft,
    required Color timerColor,
    required String location,
    required String seller,
    String? imagePath,
  }) {
    final bool isUrgent = timeLeft.startsWith('00:');

    return FadeSlideIn(
      delayMs: delayMs,
      child: Container(
        width: 204,
        margin: const EdgeInsets.only(right: PanenaraTheme.space16),
        decoration: BoxDecoration(
          color: PanenaraTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(PanenaraTheme.cardRadius),
          border: Border.all(color: PanenaraTheme.borderSubtle),
          boxShadow: PanenaraTheme.cardShadow,
        ),
        child: ScaleTapCard(
          borderRadius: BorderRadius.circular(PanenaraTheme.cardRadius),
          onTap: () => _openDetailLelang(
            context,
            heroTag: heroTag,
            title: title,
            weight: weight,
            currentBid: currentBid,
            startPrice: startPrice,
            timeLeft: timeLeft,
            location: location,
            seller: seller,
            imagePath: imagePath,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Hero(
                    tag: heroTag,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(PanenaraTheme.cardRadius),
                      ),
                      child: imagePath != null
                          ? Image.asset(
                              imagePath,
                              height: 108,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              height: 108,
                              color: PanenaraTheme.lightMint,
                              child: Center(
                                child: Icon(
                                  PhosphorIconsFill.plant,
                                  color: PanenaraTheme.primaryGreen,
                                  size: 36,
                                ),
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: PanenaraPulseBadge(
                      isUrgent: isUrgent,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isUrgent
                              ? PanenaraTheme.dangerRed
                              : Colors.white.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: PanenaraTheme.inputShadow,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              PhosphorIconsBold.timer,
                              size: 11,
                              color: isUrgent ? Colors.white : timerColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              timeLeft,
                              style: PanenaraTheme.labelSmall.copyWith(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isUrgent ? Colors.white : timerColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: PanenaraTheme.titleSmall.copyWith(fontSize: 13.5),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$weight • $location',
                        style: PanenaraTheme.labelSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Text(
                        'Penawaran tertinggi',
                        style: PanenaraTheme.labelSmall.copyWith(fontSize: 10),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          currentBid,
                          style: PanenaraTheme.titleMedium.copyWith(
                            color: PanenaraTheme.primaryGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _projectCard(
    BuildContext context,
    String title,
    String location,
    String target,
    double progress,
    String percent,
    String roi,
  ) {
    return PanenaraCard(
      onTap: () => widget.onNavigateTab?.call(2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: PanenaraTheme.titleSmall.copyWith(fontSize: 15),
                ),
              ),
              const SizedBox(width: PanenaraTheme.space8),
              PanenaraBadge(label: 'ROI $roi'),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                PhosphorIconsRegular.mapPin,
                size: 13,
                color: PanenaraTheme.textMuted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  location,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: PanenaraTheme.bodyMuted.copyWith(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: PanenaraTheme.space16),
          AnimatedProgressBar(value: progress, height: 8),
          const SizedBox(height: PanenaraTheme.space8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Terkumpul: $percent',
                style: PanenaraTheme.labelSmall.copyWith(
                  color: PanenaraTheme.primaryGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Target: $target',
                style: PanenaraTheme.labelSmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _newsCard(
    BuildContext context,
    String title,
    String time,
    String excerpt,
  ) {
    return FadeSlideIn(
      delayMs: 120,
      child: PanenaraCard(
        onTap: () {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(PanenaraTheme.cardRadius),
              ),
              title: Text(title, style: PanenaraTheme.titleMedium),
              content: Text(excerpt, style: PanenaraTheme.bodyMedium),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Tutup',
                    style: PanenaraTheme.titleSmall.copyWith(
                      color: PanenaraTheme.primaryGreen,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: PanenaraTheme.titleSmall,
                  ),
                ),
                const SizedBox(width: PanenaraTheme.space8),
                Text(time, style: PanenaraTheme.labelSmall),
              ],
            ),
            const SizedBox(height: PanenaraTheme.space8),
            Text(
              excerpt,
              style: PanenaraTheme.bodyMuted,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Halaman Detail Lelang dengan Hero Transition dari Kartu Beranda.
class _BerandaLelangDetailScreen extends StatelessWidget {
  final String heroTag;
  final String title;
  final String weight;
  final String currentBid;
  final String startPrice;
  final String timeLeft;
  final String location;
  final String seller;
  final String? imagePath;
  final VoidCallback onOpenAuctionTab;
  final VoidCallback onBidTap;

  const _BerandaLelangDetailScreen({
    required this.heroTag,
    required this.title,
    required this.weight,
    required this.currentBid,
    required this.startPrice,
    required this.timeLeft,
    required this.location,
    required this.seller,
    required this.onOpenAuctionTab,
    required this.onBidTap,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PanenaraTheme.scaffoldBg,
      appBar: AppBar(
        backgroundColor: PanenaraTheme.darkGreenBg,
        leading: IconButton(
          icon: Icon(PhosphorIconsRegular.arrowLeft, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Detail Komoditas Lelang',
          style: PanenaraTheme.titleMedium.copyWith(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(PanenaraTheme.space24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: heroTag,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(PanenaraTheme.cardRadius),
                child: imagePath != null
                    ? Image.asset(
                        imagePath!,
                        width: double.infinity,
                        height: 210,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: double.infinity,
                        height: 210,
                        color: PanenaraTheme.lightMint,
                        child: Icon(
                          PhosphorIconsFill.plant,
                          color: PanenaraTheme.primaryGreen,
                          size: 64,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: PanenaraTheme.space16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(title, style: PanenaraTheme.headlineMedium),
                ),
                const SizedBox(width: PanenaraTheme.space8),
                PanenaraBadge(
                  label: timeLeft,
                  icon: PhosphorIconsBold.timer,
                ),
              ],
            ),
            const SizedBox(height: PanenaraTheme.space8),
            Row(
              children: [
                Icon(PhosphorIconsRegular.mapPin, size: 15, color: PanenaraTheme.textMuted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '$location • $seller',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: PanenaraTheme.bodyMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: PanenaraTheme.space24),
            PanenaraCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _detailMetric('Jumlah Stok', weight)),
                      Expanded(child: _detailMetric('Harga Awal', startPrice)),
                    ],
                  ),
                  const SizedBox(height: PanenaraTheme.space16),
                  Row(
                    children: [
                      Expanded(
                        child: _detailMetric(
                          'Tawaran Tertinggi',
                          currentBid,
                          highlight: true,
                        ),
                      ),
                      Expanded(child: _detailMetric('Sisa Waktu', timeLeft)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: PanenaraTheme.space24),
            Row(
              children: [
                Expanded(
                  child: PanenaraButton(
                    label: 'Pasar Lelang',
                    variant: PanenaraButtonVariant.outlined,
                    onPressed: onOpenAuctionTab,
                  ),
                ),
                const SizedBox(width: PanenaraTheme.space16),
                Expanded(
                  child: PanenaraButton(
                    label: 'Tawar Sekarang',
                    icon: PhosphorIconsFill.gavel,
                    onPressed: onBidTap,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailMetric(String label, String value, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: PanenaraTheme.labelSmall),
        const SizedBox(height: 4),
        Text(
          value,
          style: PanenaraTheme.titleMedium.copyWith(
            color: highlight ? PanenaraTheme.primaryGreen : PanenaraTheme.textDark,
          ),
        ),
      ],
    );
  }
}
