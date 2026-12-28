import 'package:flutter/material.dart';
import '../../theme/panenara_theme.dart';

/// ============================================================================
/// WIDGET ANIMASI PANENARA (200-400 MS & MENDUKUNG REDUCE MOTION)
/// ============================================================================
/// Seluruh animasi menghormati pengaturan aksesibilitas perangkat
/// (`MediaQuery.disableAnimationsOf(context)`).
/// ============================================================================

bool shouldReduceMotion(BuildContext context) {
  return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int delayMs;
  final double offsetY;
  final Duration duration;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.offsetY = 14,
    this.duration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    if (shouldReduceMotion(context)) return child;

    final clampedDelay = delayMs.clamp(0, 160);
    final totalMs = (duration.inMilliseconds + clampedDelay).clamp(200, 400);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: totalMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, childWidget) {
        final double delayRatio = clampedDelay / totalMs;
        final double progress = value <= delayRatio
            ? 0.0
            : ((value - delayRatio) / (1.0 - delayRatio)).clamp(0.0, 1.0);

        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, offsetY * (1.0 - progress)),
            child: childWidget,
          ),
        );
      },
      child: child,
    );
  }
}

class ScaleTapCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius borderRadius;

  const ScaleTapCard({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(PanenaraTheme.cardRadius),
    ),
  });

  @override
  State<ScaleTapCard> createState() => _ScaleTapCardState();
}

class _ScaleTapCardState extends State<ScaleTapCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final reduce = shouldReduceMotion(context);
    return AnimatedScale(
      scale: (!reduce && _isPressed) ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        borderRadius: widget.borderRadius,
        child: InkWell(
          borderRadius: widget.borderRadius,
          onTap: widget.onTap,
          onTapDown: widget.onTap != null
              ? (_) => setState(() => _isPressed = true)
              : null,
          onTapUp: widget.onTap != null
              ? (_) => setState(() => _isPressed = false)
              : null,
          onTapCancel: widget.onTap != null
              ? () => setState(() => _isPressed = false)
              : null,
          child: widget.child,
        ),
      ),
    );
  }
}

class AnimatedProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final Color? color;
  final Color? backgroundColor;

  const AnimatedProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    if (shouldReduceMotion(context)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: LinearProgressIndicator(
          value: target,
          backgroundColor: backgroundColor ?? PanenaraTheme.lightMint,
          valueColor: AlwaysStoppedAnimation<Color>(
            color ?? PanenaraTheme.primaryGreen,
          ),
          minHeight: height,
        ),
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: target),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: LinearProgressIndicator(
            value: animatedValue,
            backgroundColor: backgroundColor ?? PanenaraTheme.lightMint,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? PanenaraTheme.primaryGreen,
            ),
            minHeight: height,
          ),
        );
      },
    );
  }
}

/// Angka metrik (mis. total portofolio) yang menghitung naik dengan halus.
class AnimatedCounterText extends StatelessWidget {
  final int value;
  final String Function(int) formatter;
  final TextStyle style;

  const AnimatedCounterText({
    super.key,
    required this.value,
    required this.formatter,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (shouldReduceMotion(context)) {
      return Text(formatter(value), style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (_, val, _) => Text(formatter(val.round()), style: style),
    );
  }
}

/// Badge countdown yang berdenyut merah saat waktu hampir habis.
class PanenaraPulseBadge extends StatefulWidget {
  final Widget child;
  final bool isUrgent;

  const PanenaraPulseBadge({
    super.key,
    required this.child,
    this.isUrgent = false,
  });

  @override
  State<PanenaraPulseBadge> createState() => _PanenaraPulseBadgeState();
}

class _PanenaraPulseBadgeState extends State<PanenaraPulseBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    if (widget.isUrgent) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant PanenaraPulseBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isUrgent && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.isUrgent && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isUrgent || shouldReduceMotion(context)) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, childWidget) => Transform.scale(
        scale: 1.0 + (_controller.value * 0.045),
        child: childWidget,
      ),
      child: widget.child,
    );
  }
}

/// Skeleton loading dengan efek kilau lembut untuk daftar/kartu.
class PanenaraSkeletonBox extends StatefulWidget {
  final double width;
  final double height;
  final double radius;

  const PanenaraSkeletonBox({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.radius = 12,
  });

  @override
  State<PanenaraSkeletonBox> createState() => _PanenaraSkeletonBoxState();
}

class _PanenaraSkeletonBoxState extends State<PanenaraSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (shouldReduceMotion(context)) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: PanenaraTheme.lightMint,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: Color.lerp(
            PanenaraTheme.lightMint,
            const Color(0xFFD0E7D7),
            _controller.value,
          ),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Animasi sukses saat menawar lelang atau mendanai proyek.
Future<void> showPanenaraSuccessDialog(
  BuildContext context, {
  required String title,
  required String subtitle,
  Widget? detailContent,
  String buttonLabel = 'Selesai',
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PanenaraTheme.cardRadius),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.5, end: 1.0),
            duration: const Duration(milliseconds: 340),
            curve: Curves.elasticOut,
            builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
            child: Container(
              padding: const EdgeInsets.all(PanenaraTheme.space16),
              decoration: const BoxDecoration(
                color: PanenaraTheme.lightMint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: PanenaraTheme.primaryGreen,
                size: 48,
              ),
            ),
          ),
          const SizedBox(height: PanenaraTheme.space16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: PanenaraTheme.headlineMedium,
          ),
          const SizedBox(height: PanenaraTheme.space8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: PanenaraTheme.bodyMuted,
          ),
          if (detailContent != null) ...[
            const SizedBox(height: PanenaraTheme.space16),
            detailContent,
          ],
          const SizedBox(height: PanenaraTheme.space24),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: PanenaraTheme.primaryGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(PanenaraTheme.buttonRadius),
                ),
                elevation: 0,
              ),
              onPressed: () => Navigator.pop(ctx),
              child: Text(buttonLabel, style: PanenaraTheme.buttonText),
            ),
          ),
        ],
      ),
    ),
  );
}
