import 'dart:math' as math;
import 'package:flutter/material.dart';

/// علم سوري متحرك مع دعم width/height/size
class SyrianFlagWidget extends StatefulWidget {
  final double? width;
  final double? height;
  final double? size;
  final bool animated;
  final bool showShadow;

  const SyrianFlagWidget({
    super.key,
    this.width,
    this.height,
    this.size,
    this.animated = true,
    this.showShadow = true,
  });

  double get _resolvedWidth => width ?? size ?? 200;
  double get _resolvedHeight => height ?? (size != null ? size! * 0.6 : 120);

  @override
  State<SyrianFlagWidget> createState() => _SyrianFlagWidgetState();
}

class _SyrianFlagWidgetState extends State<SyrianFlagWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _waveAnimation;
  late Animation<double> _fadeIn;

  static const Color _red = Color(0xFFCE1126);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _black = Color(0xFF000000);
  static const Color _green = Color(0xFF007A3D);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _waveAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );

    if (widget.animated) {
      _controller.repeat(reverse: true);
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double flagWidth = widget._resolvedWidth;
    final double flagHeight = widget._resolvedHeight;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return FadeTransition(
          opacity: _fadeIn,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildFlag(flagWidth, flagHeight),
                if (widget.showShadow) ...[
                  const SizedBox(height: 8),
                  _buildGroundShadow(flagWidth),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFlag(double w, double h) {
    return Container(
      decoration: widget.showShadow
          ? BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(3, 6),
                ),
              ],
            )
          : null,
      child: ClipPath(
        clipper: _FlagWaveClipper(_waveAnimation.value),
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(
            children: [
              _buildStripes(w, h),
              _buildStars(w, h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStripes(double w, double h) {
    return Column(
      children: [
        Expanded(child: Container(color: _red, width: w)),
        Expanded(child: Container(color: _white, width: w)),
        Expanded(child: Container(color: _black, width: w)),
      ],
    );
  }

  Widget _buildStars(double w, double h) {
    final double stripeH = h / 3;
    final double starY = stripeH + stripeH / 2;
    final double starSize = stripeH * 0.55;
    final double halfStar = starSize / 2;

    return Stack(
      children: [
        // نجمة يمنى
        Positioned(
          left: w * 0.25 - halfStar,
          top: starY - halfStar,
          child: Icon(Icons.star, color: _green, size: starSize),
        ),
        // نجمة وسطى
        Positioned(
          left: w * 0.5 - halfStar,
          top: starY - halfStar,
          child: Icon(Icons.star, color: _green, size: starSize),
        ),
        // نجمة يسرى
        Positioned(
          left: w * 0.75 - halfStar,
          top: starY - halfStar,
          child: Icon(Icons.star, color: _green, size: starSize),
        ),
      ],
    );
  }

  Widget _buildGroundShadow(double flagWidth) {
    return Container(
      width: flagWidth * 0.8,
      height: 6,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(50),
        gradient: RadialGradient(
          colors: [
            Colors.black.withValues(alpha: 0.2),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

// ─── FlagWaveClipper ─────────────────────────────────────────────────────────

class _FlagWaveClipper extends CustomClipper<Path> {
  final double animationValue;
  const _FlagWaveClipper(this.animationValue);

  @override
  Path getClip(Size size) {
    final path = Path();
    const waves = 3;
    final amplitude = size.height * 0.015;
    final segmentW = size.width / (waves * 2);

    path.moveTo(0, 0);

    for (int i = 0; i < waves * 2; i++) {
      final x1 = segmentW * i + segmentW / 2;
      final x2 = segmentW * (i + 1);
      final y1 = math.sin(animationValue * math.pi + i * math.pi) * amplitude;
      final y2 =
          math.sin(animationValue * math.pi + (i + 1) * math.pi) * amplitude;
      path.quadraticBezierTo(x1, y1, x2, y2);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(_FlagWaveClipper old) =>
      old.animationValue != animationValue;
}

// ─── SyrianFlagPrefix ────────────────────────────────────────────────────────

/// أيقونة علم صغيرة تُستخدم كـ prefix في حقول الإدخال
class SyrianFlagPrefix extends StatelessWidget {
  const SyrianFlagPrefix({super.key});

  @override
  Widget build(BuildContext context) {
    return const SyrianFlagWidget(
      width: 32,
      height: 22,
      animated: false,
      showShadow: false,
    );
  }
}
