import 'package:flutter/material.dart';
import '../../theme/panenara_theme.dart';

/// ============================================================================
/// WIDGET ANIMASI & UI REUSABLE PANENARA
/// ============================================================================
/// Berisi komponen animasi ringan untuk meningkatkan kenyamanan pengguna:
/// - [FadeSlideIn]         : Animasi masuk halus (fade + slide vertikal).
/// - [ScaleTapCard]        : Efek tekan taktil (micro-interaction) pada kartu.
/// - [AnimatedProgressBar] : Animasi halus untuk progress bar pendanaan/proyek.
/// ============================================================================

class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int delayMs;
  final double offsetY;
  final Duration duration;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.offsetY = 16,
    this.duration = const Duration(milliseconds: 420),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: duration.inMilliseconds + delayMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, childWidget) {
        final double delayRatio =
            delayMs == 0 ? 0.0 : delayMs / (duration.inMilliseconds + delayMs);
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
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  @override
  State<ScaleTapCard> createState() => _ScaleTapCardState();
}

class _ScaleTapCardState extends State<ScaleTapCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _isPressed ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        borderRadius: widget.borderRadius,
        child: InkWell(
          borderRadius: widget.borderRadius,
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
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
    this.height = 7,
    this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final target = value.clamp(0.0, 1.0);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: target),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(height / 2),
          child: LinearProgressIndicator(
            value: animatedValue,
            backgroundColor: backgroundColor ?? Colors.grey.shade200,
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
