import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../theme/panenara_theme.dart';
import 'panenara_animated_widgets.dart';
import 'panenara_widgets.dart';

/// ============================================================================
/// KOMPONEN UI REUSABLE PANENARA
/// ============================================================================
/// - [PanenaraButton]    : Tombol primary / secondary / outlined dengan efek tekan
/// - [PanenaraCard]      : Kartu radius 20, bayangan lembut, border halus
/// - [PanenaraChip]      : Chip filter kategori
/// - [PanenaraBadge]     : Badge status & ROI
/// - [PanenaraTextField] : Input seragam
/// - [PanenaraAppBar]    : AppBar dengan logo Panenara tetap (tidak diubah)
/// - [PanenaraBottomNav] : Bottom bar dengan indikator bergeser & ikon memantul
/// - [PanenaraEmptyState]: Empty state ramah pengguna
/// ============================================================================

enum PanenaraButtonVariant { primary, secondary, outlined }

class PanenaraButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PanenaraButtonVariant variant;
  final bool isLoading;
  final double height;

  const PanenaraButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = PanenaraButtonVariant.primary,
    this.isLoading = false,
    this.height = 46,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOutlined = variant == PanenaraButtonVariant.outlined;
    final Color bgColor = variant == PanenaraButtonVariant.primary
        ? PanenaraTheme.primaryGreen
        : (variant == PanenaraButtonVariant.secondary
            ? PanenaraTheme.darkGreenBg
            : Colors.transparent);

    return ScaleTapCard(
      borderRadius: BorderRadius.circular(PanenaraTheme.buttonRadius),
      onTap: isLoading ? null : onPressed,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: PanenaraTheme.space16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(PanenaraTheme.buttonRadius),
          border: isOutlined
              ? Border.all(color: PanenaraTheme.primaryGreen, width: 1.4)
              : null,
          boxShadow: (!isOutlined && onPressed != null)
              ? PanenaraTheme.buttonShadow
              : null,
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(
                        icon,
                        size: 18,
                        color: isOutlined
                            ? PanenaraTheme.primaryGreen
                            : Colors.white,
                      ),
                      const SizedBox(width: PanenaraTheme.space8),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PanenaraTheme.buttonText.copyWith(
                          color: isOutlined
                              ? PanenaraTheme.primaryGreen
                              : Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class PanenaraCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? borderColor;

  const PanenaraCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: PanenaraTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(PanenaraTheme.cardRadius),
        border: Border.all(color: borderColor ?? PanenaraTheme.borderSubtle),
        boxShadow: PanenaraTheme.cardShadow,
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(PanenaraTheme.space16),
        child: child,
      ),
    );

    if (onTap == null) return content;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: PanenaraTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(PanenaraTheme.cardRadius),
        border: Border.all(color: borderColor ?? PanenaraTheme.borderSubtle),
        boxShadow: PanenaraTheme.cardShadow,
      ),
      child: ScaleTapCard(
        borderRadius: BorderRadius.circular(PanenaraTheme.cardRadius),
        onTap: onTap,
        child: Padding(
          padding: padding ?? const EdgeInsets.all(PanenaraTheme.space16),
          child: child,
        ),
      ),
    );
  }
}

class PanenaraChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const PanenaraChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        margin: const EdgeInsets.only(right: PanenaraTheme.space8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? PanenaraTheme.primaryGreen
              : PanenaraTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(PanenaraTheme.chipRadius),
          border: Border.all(
            color: selected
                ? PanenaraTheme.primaryGreen
                : PanenaraTheme.borderSubtle,
          ),
          boxShadow: selected ? PanenaraTheme.buttonShadow : PanenaraTheme.inputShadow,
        ),
        child: Text(
          label,
          style: PanenaraTheme.labelSmall.copyWith(
            fontSize: 12,
            color: selected ? Colors.white : PanenaraTheme.textDark,
          ),
        ),
      ),
    );
  }
}

class PanenaraBadge extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;
  final bool showDot;

  const PanenaraBadge({
    super.key,
    required this.label,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? PanenaraTheme.lightMint;
    final fg = textColor ?? PanenaraTheme.primaryGreen;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(PanenaraTheme.chipRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: PanenaraTheme.labelSmall.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class PanenaraTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? prefixIcon;
  final String? prefixText;
  final TextInputType keyboardType;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const PanenaraTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.prefixIcon,
    this.prefixText,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      onChanged: onChanged,
      style: PanenaraTheme.inputText,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: PanenaraTheme.bodyMuted,
        hintText: hint,
        hintStyle: PanenaraTheme.inputHint,
        prefixText: prefixText,
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: PanenaraTheme.primaryGreen, size: 20)
            : null,
        filled: true,
        fillColor: PanenaraTheme.surfaceSoft,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: PanenaraTheme.space16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PanenaraTheme.inputRadius),
          borderSide: const BorderSide(color: PanenaraTheme.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PanenaraTheme.inputRadius),
          borderSide: const BorderSide(color: PanenaraTheme.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PanenaraTheme.inputRadius),
          borderSide: const BorderSide(
            color: PanenaraTheme.primaryGreen,
            width: 1.6,
          ),
        ),
      ),
    );
  }
}

/// AppBar utama aplikasi Panenara (logo tetap tidak diubah).
class PanenaraAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onNotificationTap;
  final bool hasUnreadNotification;

  const PanenaraAppBar({
    super.key,
    required this.onNotificationTap,
    this.hasUnreadNotification = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: PanenaraTheme.darkGreenBg,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: PanenaraTheme.space16,
      title: const PanenaraBrandLogo(iconSize: 22, fontSize: 20),
      actions: [
        Stack(
          children: [
            IconButton(
              icon: Icon(
                PhosphorIconsRegular.bell,
                color: PanenaraTheme.textWhite,
                size: 23,
              ),
              onPressed: onNotificationTap,
              tooltip: 'Notifikasi',
            ),
            if (hasUnreadNotification)
              Positioned(
                right: 10,
                top: 10,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: PanenaraTheme.goldAccent,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: PanenaraTheme.darkGreenBg,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: PanenaraTheme.space8),
      ],
    );
  }
}

class PanenaraNavItem {
  final String label;
  final IconData inactiveIcon;
  final IconData activeIcon;

  const PanenaraNavItem({
    required this.label,
    required this.inactiveIcon,
    required this.activeIcon,
  });
}

/// Bottom navigation bar dengan indikator bergeser & ikon memantul ringan.
class PanenaraBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<PanenaraNavItem> items;

  const PanenaraBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final reduce = shouldReduceMotion(context);

    return Container(
      decoration: BoxDecoration(
        color: PanenaraTheme.surfaceWhite,
        border: const Border(top: BorderSide(color: PanenaraTheme.borderSubtle)),
        boxShadow: [
          BoxShadow(
            color: PanenaraTheme.darkGreenBg.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: PanenaraTheme.space8,
            vertical: PanenaraTheme.space8,
          ),
          child: LayoutBuilder(
            builder: (ctx, constraints) {
              final itemWidth = constraints.maxWidth / items.length;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: reduce
                        ? Duration.zero
                        : const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    left: currentIndex * itemWidth + 4,
                    top: 0,
                    bottom: 0,
                    width: itemWidth - 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: PanenaraTheme.lightMint,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  Row(
                    children: List.generate(items.length, (i) {
                      final active = i == currentIndex;
                      final item = items[i];
                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => onTap(i),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedScale(
                                  scale: (!reduce && active) ? 1.12 : 1.0,
                                  duration: const Duration(milliseconds: 240),
                                  curve: Curves.elasticOut,
                                  child: Icon(
                                    active ? item.activeIcon : item.inactiveIcon,
                                    size: 22,
                                    color: active
                                        ? PanenaraTheme.primaryGreen
                                        : PanenaraTheme.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: PanenaraTheme.labelSmall.copyWith(
                                    fontSize: 11,
                                    fontWeight: active
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: active
                                        ? PanenaraTheme.primaryGreen
                                        : PanenaraTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class PanenaraEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const PanenaraEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(PanenaraTheme.space32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(PanenaraTheme.space16),
              decoration: const BoxDecoration(
                color: PanenaraTheme.lightMint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: PanenaraTheme.primaryGreen),
            ),
            const SizedBox(height: PanenaraTheme.space16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: PanenaraTheme.titleMedium,
            ),
            const SizedBox(height: PanenaraTheme.space8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: PanenaraTheme.bodyMuted,
            ),
          ],
        ),
      ),
    );
  }
}
