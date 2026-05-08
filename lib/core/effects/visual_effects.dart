// lib/core/effects/visual_effects.dart

import 'package:flutter/material.dart';

// ─── دالة مساعدة للتوافق مع إصدارات Flutter المختلفة ────────────────────────
// withValues متاحة من Flutter 3.16+ — نستخدم withOpacity كـ fallback

extension ColorCompat on Color {
  /// يختار تلقائياً بين withValues و withOpacity حسب الإصدار
  Color withAlphaCompat(double opacity) {
    assert(opacity >= 0.0 && opacity <= 1.0);
    try {
      // Flutter 3.16+
      return withValues(alpha: opacity);
    } catch (_) {
      // Flutter 3.0 - 3.15
      // ignore: deprecated_member_use
      return withOpacity(opacity);
    }
  }
}

// ─── Base: التأثير القاعدي ────────────────────────────────────────────────────

/// فئة قاعدية مجردة لجميع التأثيرات البصرية.
///
/// توفر الخصائص المشتركة (الحجم، الشفافية، الاتجاه) وتُلزم
/// الفئات الفرعية بتنفيذ [buildEffect].
///
/// **الأداء:** لا تستخدم BackdropFilter، آمنة على الويب والموبايل.
abstract class BaseVisualEffect extends StatelessWidget {
  /// شفافية التأثير الكلية (0.0 شفاف — 1.0 معتم)
  final double opacity;

  /// الاتجاه الابتدائي للتأثير
  final AlignmentGeometry begin;

  /// الاتجاه النهائي للتأثير
  final AlignmentGeometry end;

  const BaseVisualEffect({
    super.key,
    this.opacity = 1.0,
    this.begin = Alignment.topLeft,
    this.end = Alignment.bottomRight,
  }) : assert(opacity >= 0.0 && opacity <= 1.0);

  /// يبني التأثير البصري الفعلي — تنفّذه الفئات الفرعية
  Widget buildEffect(BuildContext context);

  @override
  Widget build(BuildContext context) {
    if (opacity == 0.0) return const SizedBox.shrink();
    if (opacity == 1.0) return buildEffect(context);
    return Opacity(opacity: opacity, child: buildEffect(context));
  }
}

// ─── 1. LinearGradientEffect: تدرج خطي ───────────────────────────────────────

/// تدرج خطي متعدد الاتجاهات قابل للتخصيص الكامل.
class LinearGradientEffect extends BaseVisualEffect {
  /// قائمة الألوان بالترتيب
  final List<Color> colors;

  /// مواضع توقف الألوان (اختياري — يوزَّع تلقائياً إن لم تُحدَّد)
  final List<double>? stops;

  /// اتجاه التدرج
  final GradientDirection direction;

  const LinearGradientEffect({
    super.key,
    required this.colors,
    this.stops,
    this.direction = GradientDirection.vertical,
    super.opacity,
  }) : assert(colors.length >= 2, 'يجب توفير لونين على الأقل');

  @override
  Widget buildEffect(BuildContext context) {
    final (begin, end) = direction.toAlignments();
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: begin,
            end: end,
            colors: colors,
            stops: stops,
          ),
        ),
      ),
    );
  }
}

/// اتجاهات التدرج المدعومة
enum GradientDirection {
  horizontal,
  vertical,
  diagonal,
  diagonalReverse,
}

extension on GradientDirection {
  (AlignmentGeometry, AlignmentGeometry) toAlignments() {
    return switch (this) {
      GradientDirection.horizontal => (
          Alignment.centerLeft,
          Alignment.centerRight
        ),
      GradientDirection.vertical => (
          Alignment.topCenter,
          Alignment.bottomCenter
        ),
      GradientDirection.diagonal => (Alignment.topLeft, Alignment.bottomRight),
      GradientDirection.diagonalReverse => (
          Alignment.topRight,
          Alignment.bottomLeft
        ),
    };
  }
}

// ─── 2. RadialShadowEffect: ظل ملون شعاعي ────────────────────────────────────

/// يحاكي تأثير الظل الملون الشعاعي باستخدام تدرجات متحدة المركز.
class RadialShadowEffect extends BaseVisualEffect {
  final Color color;
  final double centerOpacity;
  final double edgeOpacity;
  final int layers;

  const RadialShadowEffect({
    super.key,
    required this.color,
    this.centerOpacity = 0.5,
    this.edgeOpacity = 0.0,
    this.layers = 4,
    super.opacity,
  })  : assert(layers >= 2 && layers <= 10),
        assert(centerOpacity >= 0.0 && centerOpacity <= 1.0),
        assert(edgeOpacity >= 0.0 && edgeOpacity <= 1.0);

  @override
  Widget buildEffect(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        children: List.generate(layers, (i) {
          final t = i / (layers - 1);
          final fraction = 1.0 - t;
          final layerOpacity = edgeOpacity + (centerOpacity - edgeOpacity) * t;
          final padding = fraction * 0.4;

          return Positioned.fill(
            left: MediaQuery.sizeOf(context).width * padding / 2,
            right: MediaQuery.sizeOf(context).width * padding / 2,
            top: MediaQuery.sizeOf(context).height * padding / 2,
            bottom: MediaQuery.sizeOf(context).height * padding / 2,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: RadialGradient(
                  colors: [
                    color.withAlphaCompat(layerOpacity),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ─── 3. MultiOverlayEffect: طبقات شفافة متعددة ───────────────────────────────

/// يدمج عدة طبقات شفافة فوق بعضها لتأثيرات مركّبة.
class MultiOverlayEffect extends BaseVisualEffect {
  final List<OverlayLayer> layers;

  const MultiOverlayEffect({
    super.key,
    required this.layers,
    super.opacity,
  }) : assert(layers.length <= 5, 'لا تتجاوز 5 طبقات للحفاظ على الأداء');

  @override
  Widget buildEffect(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        children: layers.map((layer) {
          return Positioned(
            top: layer.top,
            left: layer.left,
            right: layer.right,
            bottom: layer.bottom,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: layer.begin,
                  end: layer.end,
                  colors: [
                    layer.color.withAlphaCompat(layer.opacity),
                    Colors.transparent,
                  ],
                  stops: layer.stops,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// تعريف طبقة واحدة داخل [MultiOverlayEffect]
class OverlayLayer {
  final Color color;
  final double opacity;
  final AlignmentGeometry begin;
  final AlignmentGeometry end;
  final List<double>? stops;
  final double? top, left, right, bottom;

  const OverlayLayer({
    required this.color,
    this.opacity = 0.2,
    this.begin = Alignment.topCenter,
    this.end = Alignment.bottomCenter,
    this.stops,
    this.top = 0,
    this.left = 0,
    this.right = 0,
    this.bottom = 0,
  });
}

// ─── 4. GlassEffect: تأثير زجاجي بدون BackdropFilter ─────────────────────────

/// يحاكي تأثير Glassmorphism بدون BackdropFilter — آمن 100% على الويب.
class GlassEffect extends StatelessWidget {
  final Widget child;
  final Color tint;
  final double tintOpacity;
  final double borderOpacity;
  final BorderRadius borderRadius;

  const GlassEffect({
    super.key,
    required this.child,
    this.tint = Colors.white,
    this.tintOpacity = 0.15,
    this.borderOpacity = 0.3,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: Border.all(
          color: tint.withAlphaCompat(borderOpacity),
          width: 0.5,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tint.withAlphaCompat(tintOpacity),
            tint.withAlphaCompat(tintOpacity * 0.5),
          ],
        ),
      ),
      child: child,
    );
  }
}

// ─── أمثلة عملية ─────────────────────────────────────────────────────────────

/// بطاقة مع تدرج خلفية
class GradientCard extends StatelessWidget {
  final List<Color> colors;
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  const GradientCard({
    super.key,
    required this.colors,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: child,
      ),
    );
  }
}

/// زر مع ظل ملون
class ShadowButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  const ShadowButton({
    super.key,
    required this.label,
    required this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          bottom: -8,
          left: 8,
          right: 8,
          height: 20,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  color.withAlphaCompat(0.6),
                  color.withAlphaCompat(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(label),
        ),
      ],
    );
  }
}

/// AppBar مع طبقة شفافة متقدمة
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Color tint;

  const GlassAppBar({
    super.key,
    required this.title,
    this.tint = Colors.white,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return GlassEffect(
      tint: tint,
      tintOpacity: 0.2,
      borderRadius: BorderRadius.zero,
      child: AppBar(
        title: Text(title),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
    );
  }
}
