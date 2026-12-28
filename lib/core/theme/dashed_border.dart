import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Bordure arrondie en pointillés nets pour matérialiser les états désactivés
/// en Mode Plein Soleil (WCAG AAA) sans jamais réduire l'opacité du texte.
class DashedRoundedRectangleBorder extends OutlinedBorder {
  final BorderRadiusGeometry borderRadius;
  final double dashLength;
  final double gapLength;

  const DashedRoundedRectangleBorder({
    super.side,
    this.borderRadius = BorderRadius.zero,
    this.dashLength = 6.0,
    this.gapLength = 4.0,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  OutlinedBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
    double? dashLength,
    double? gapLength,
  }) {
    return DashedRoundedRectangleBorder(
      side: side ?? this.side,
      borderRadius: borderRadius ?? this.borderRadius,
      dashLength: dashLength ?? this.dashLength,
      gapLength: gapLength ?? this.gapLength,
    );
  }

  @override
  ShapeBorder scale(double t) {
    return DashedRoundedRectangleBorder(
      side: side.scale(t),
      borderRadius: borderRadius * t,
      dashLength: dashLength * t,
      gapLength: gapLength * t,
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    final resolved = borderRadius.resolve(textDirection);
    final outer = resolved.toRRect(rect);
    final inner = outer.deflate(side.width);
    return Path()..addRRect(inner);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final resolved = borderRadius.resolve(textDirection);
    return Path()..addRRect(resolved.toRRect(rect));
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width <= 0) return;

    final resolved = borderRadius.resolve(textDirection);
    final rrect = resolved.toRRect(rect).deflate(side.width / 2);
    final sourcePath = Path()..addRRect(rrect);

    final dashedPath = Path();
    final safeDash = dashLength > 0 ? dashLength : 6.0;
    final safeGap = gapLength > 0 ? gapLength : 4.0;

    for (final ui.PathMetric metric in sourcePath.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = distance + safeDash;
        dashedPath.addPath(
          metric.extractPath(
            distance,
            end < metric.length ? end : metric.length,
          ),
          Offset.zero,
        );
        distance = end + safeGap;
      }
    }

    final paint = side.toPaint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt;

    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DashedRoundedRectangleBorder &&
        other.side == side &&
        other.borderRadius == borderRadius &&
        other.dashLength == dashLength &&
        other.gapLength == gapLength;
  }

  @override
  int get hashCode => Object.hash(side, borderRadius, dashLength, gapLength);
}
