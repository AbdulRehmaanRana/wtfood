import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../main.dart';

/// Reusable 4-layer Pakistani Truck-Art decorative border strip:
/// 1. Hot Pink Scalloped Lace (#E91E63)
/// 2. Marigold Orange Sunburst Arches (#F58220) with radial rays & 6-petal flowers
/// 3. 3D Faceted Green Prism Triangles (Lime #6DBE45 / Emerald #1B7A43)
/// 4. Deep Maroon Dotted Trim (#6E0D1B)
class TruckArtStrip extends StatelessWidget {
  final double height;

  const TruckArtStrip({super.key, this.height = 64});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: const ClipRect(
          child: CustomPaint(painter: _TruckArtStripPainter()),
        ),
      ),
    );
  }
}

class _TruckArtStripPainter extends CustomPainter {
  const _TruckArtStripPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final w = size.width;
    final h = size.height;
    final isFullDetail = h >= 36;

    // Choose an integer number of arches so patterns tile edge-to-edge cleanly.
    final targetArchWidth = isFullDetail ? h * 1.12 : h * 1.5;
    final archCount = (w / targetArchWidth).round().clamp(4, 32);
    final archW = w / archCount;

    // Vertical band coordinates (top -> bottom).
    final pinkBottom = h * 0.25;
    final archTop = h * 0.16;
    final archBase = h * 0.80;
    final prismPeakY = h * 0.58;
    final prismBaseY = h * 0.90;

    // -------------------------------------------------------------------------
    // Layer 1: Hot Pink Scalloped Lace (#E91E63)
    // -------------------------------------------------------------------------
    final pinkPaint = Paint()..color = TruckArtColors.hotPink;
    canvas.drawRect(Rect.fromLTWH(0, 0, w, archBase), pinkPaint);

    final whiteStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = isFullDetail ? 1.3 : 0.9;
    final whiteFill = Paint()..color = Colors.white;

    // Top hairline + repeating white hanging lace scallops & pearl drops.
    final topLineY = isFullDetail ? 2.0 : 1.0;
    canvas.drawLine(Offset(0, topLineY), Offset(w, topLineY), whiteStroke);

    final laceCount = archCount * (isFullDetail ? 5 : 3);
    final laceW = w / laceCount;
    final laceRadius = laceW * 0.48;

    for (var i = 0; i < laceCount; i++) {
      final cx = (i + 0.5) * laceW;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, topLineY), radius: laceRadius),
        0,
        math.pi,
        false,
        whiteStroke,
      );
      if (isFullDetail) {
        canvas.drawCircle(
          Offset(cx, topLineY + laceRadius + 2.4),
          1.4,
          whiteFill,
        );
      }
    }

    // -------------------------------------------------------------------------
    // Layer 2: Marigold Orange Sunburst Arches (#F58220) + 6-Petal Medallions
    // -------------------------------------------------------------------------
    final orangePaint = Paint()..color = TruckArtColors.marigoldOrange;
    final maroonPaint = Paint()..color = TruckArtColors.deepMaroon;
    final goldPaint = Paint()..color = TruckArtColors.goldenYellow;

    for (var i = 0; i < archCount; i++) {
      final left = i * archW;
      final right = left + archW;
      final cx = (left + right) / 2;

      // Domed marigold orange arch.
      final archPath = Path()
        ..moveTo(left, archBase)
        ..lineTo(left, pinkBottom + (archBase - archTop) * 0.28)
        ..quadraticBezierTo(
          cx,
          archTop - h * 0.08,
          right,
          pinkBottom + (archBase - archTop) * 0.28,
        )
        ..lineTo(right, archBase)
        ..close();
      canvas.drawPath(archPath, orangePaint);

      // Soft white arch outline for folk-art separation.
      canvas.drawPath(
        archPath,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isFullDetail ? 1.1 : 0.7,
      );

      if (isFullDetail) {
        // Dotted maroon bead arc inside upper curve of the arch.
        final arcR = archW * 0.36;
        final arcCenterY = archBase - h * 0.24;
        for (var d = 0; d <= 6; d++) {
          final angle = math.pi + (math.pi * (d + 0.8) / 7.6);
          final dx = cx + arcR * math.cos(angle);
          final dy = arcCenterY + (arcR * 0.78) * math.sin(angle);
          canvas.drawCircle(Offset(dx, dy), 1.3, maroonPaint);
        }

        // Golden yellow 4-point star near the crown of each arch.
        _drawFourPointStar(
          canvas,
          Offset(cx, archTop + h * 0.16),
          h * 0.075,
          goldPaint,
        );

        // White radial sunburst fan rays radiating from bottom center of arch.
        final rayOrigin = Offset(cx, archBase - 1);
        final rayLen = h * 0.30;
        final rayPaint = Paint()
          ..color = Colors.white
          ..strokeWidth = 1.35
          ..strokeCap = StrokeCap.round;

        for (var r = -2; r <= 2; r++) {
          final angle = -math.pi / 2 + (r * 0.24);
          final tip = Offset(
            rayOrigin.dx + rayLen * math.cos(angle),
            rayOrigin.dy + rayLen * math.sin(angle),
          );
          canvas.drawLine(rayOrigin, tip, rayPaint);
          canvas.drawCircle(tip, 1.4, whiteFill);
        }
      } else {
        // Compact gold center dot for slim 20px strip.
        canvas.drawCircle(
          Offset(cx, (archTop + archBase) * 0.52),
          h * 0.11,
          goldPaint,
        );
      }
    }

    // Alternating 6-petal flower medallions between arches.
    for (var i = 0; i <= archCount; i++) {
      final fx = i * archW;
      final fy = archTop + (archBase - archTop) * 0.38;
      final isPinkFlower = i.isEven;

      if (isFullDetail) {
        // Two tiny maroon leaves tucked below the flower.
        _drawTinyLeaf(
          canvas,
          Offset(fx - 4.5, fy + h * 0.17),
          -0.6,
          maroonPaint,
        );
        _drawTinyLeaf(
          canvas,
          Offset(fx + 4.5, fy + h * 0.17),
          0.6,
          maroonPaint,
        );

        _drawSixPetalFlower(
          canvas,
          center: Offset(fx, fy),
          radius: h * 0.14,
          petalColor: isPinkFlower
              ? TruckArtColors.hotPink
              : TruckArtColors.goldenYellow,
          centerColor: isPinkFlower
              ? TruckArtColors.goldenYellow
              : TruckArtColors.hotPink,
        );
      } else {
        canvas.drawCircle(
          Offset(fx, fy),
          h * 0.13,
          isPinkFlower ? pinkPaint : goldPaint,
        );
      }
    }

    // -------------------------------------------------------------------------
    // Layer 4 Background Base: Deep Maroon Dotted Trim (#6E0D1B)
    // (Painted behind Layer 3 prisms so triangle seams meet crisply)
    // -------------------------------------------------------------------------
    canvas.drawRect(
      Rect.fromLTWH(0, prismPeakY + (h - prismPeakY) * 0.35, w, h),
      maroonPaint,
    );

    // -------------------------------------------------------------------------
    // Layer 3: 3D Faceted Green Prism Band (Lime #6DBE45 / Emerald #1B7A43)
    // -------------------------------------------------------------------------
    final limePaint = Paint()..color = TruckArtColors.limeGreen;
    final emeraldPaint = Paint()..color = TruckArtColors.emeraldGreen;

    final prismCount = archCount * 2;
    final prismW = w / prismCount;

    for (var i = 0; i < prismCount; i++) {
      final leftX = i * prismW;
      final midX = leftX + prismW / 2;
      final rightX = leftX + prismW;

      // Left lit facet (#6DBE45).
      final leftFacet = Path()
        ..moveTo(leftX, prismBaseY)
        ..lineTo(midX, prismPeakY)
        ..lineTo(midX, prismBaseY)
        ..close();
      canvas.drawPath(leftFacet, limePaint);

      // Right shaded facet (#1B7A43).
      final rightFacet = Path()
        ..moveTo(midX, prismBaseY)
        ..lineTo(midX, prismPeakY)
        ..lineTo(rightX, prismBaseY)
        ..close();
      canvas.drawPath(rightFacet, emeraldPaint);
    }

    // -------------------------------------------------------------------------
    // Layer 4 Foreground Details: Maroon Arches & Crisp White Dotted Beads
    // -------------------------------------------------------------------------
    final trimTop = prismBaseY - (isFullDetail ? 3.0 : 1.2);
    for (var i = 0; i < prismCount; i++) {
      final leftX = i * prismW;
      final midX = leftX + prismW / 2;
      final rightX = leftX + prismW;

      // Maroon peak rising slightly between green prism bases + white notch.
      final maroonArch = Path()
        ..moveTo(leftX + prismW * 0.14, h)
        ..lineTo(midX, trimTop)
        ..lineTo(rightX - prismW * 0.14, h)
        ..close();
      canvas.drawPath(maroonArch, maroonPaint);

      // Small white geometric triangle accents at seam joints.
      final notch = Path()
        ..moveTo(leftX - prismW * 0.10, h)
        ..lineTo(leftX, prismBaseY)
        ..lineTo(leftX + prismW * 0.10, h)
        ..close();
      canvas.drawPath(notch, whiteFill);

      // Tiny white dotted arch along the maroon base.
      if (isFullDetail) {
        canvas.drawCircle(Offset(midX, h - 2.6), 1.15, whiteFill);
        canvas.drawCircle(
          Offset(midX - prismW * 0.15, h - 1.6),
          0.95,
          whiteFill,
        );
        canvas.drawCircle(
          Offset(midX + prismW * 0.15, h - 1.6),
          0.95,
          whiteFill,
        );
      } else {
        canvas.drawCircle(Offset(midX, h - 1.3), 0.8, whiteFill);
      }
    }
  }

  void _drawSixPetalFlower(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color petalColor,
    required Color centerColor,
  }) {
    final whiteFill = Paint()..color = Colors.white;
    final petalPaint = Paint()..color = petalColor;
    final petalR = radius * 0.44;
    final orbitR = radius * 0.54;

    // White halo outline behind petals.
    for (var p = 0; p < 6; p++) {
      final angle = p * math.pi / 3;
      final pos = Offset(
        center.dx + orbitR * math.cos(angle),
        center.dy + orbitR * math.sin(angle),
      );
      canvas.drawCircle(pos, petalR + 1.1, whiteFill);
    }
    // Colored petals.
    for (var p = 0; p < 6; p++) {
      final angle = p * math.pi / 3;
      final pos = Offset(
        center.dx + orbitR * math.cos(angle),
        center.dy + orbitR * math.sin(angle),
      );
      canvas.drawCircle(pos, petalR, petalPaint);
    }
    // Center medallion dot.
    canvas.drawCircle(center, petalR * 0.82, whiteFill);
    canvas.drawCircle(center, petalR * 0.62, Paint()..color = centerColor);
  }

  void _drawTinyLeaf(Canvas canvas, Offset pos, double tilt, Paint paint) {
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(tilt);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 6.5, height: 3.4),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Draws a crisp 4-point folk-art sparkle star.
void _drawFourPointStar(
  Canvas canvas,
  Offset center,
  double radius,
  Paint paint,
) {
  final inner = radius * 0.34;
  final path = Path()
    ..moveTo(center.dx, center.dy - radius)
    ..lineTo(center.dx + inner, center.dy - inner)
    ..lineTo(center.dx + radius, center.dy)
    ..lineTo(center.dx + inner, center.dy + inner)
    ..lineTo(center.dx, center.dy + radius)
    ..lineTo(center.dx - inner, center.dy + inner)
    ..lineTo(center.dx - radius, center.dy)
    ..lineTo(center.dx - inner, center.dy - inner)
    ..close();
  canvas.drawPath(path, paint);
}

/// Subtle warm scalloped divider line (#E6DCC8) above the bottom navigation bar.
class ScallopedLaceDivider extends StatelessWidget {
  const ScallopedLaceDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: SizedBox(
        width: double.infinity,
        height: 10,
        child: CustomPaint(painter: _ScallopedLaceDividerPainter()),
      ),
    );
  }
}

class _ScallopedLaceDividerPainter extends CustomPainter {
  const _ScallopedLaceDividerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = TruckArtColors.warmBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawLine(const Offset(0, 1), Offset(size.width, 1), stroke);

    const scallopW = 14.0;
    final count = (size.width / scallopW).ceil();
    for (var i = 0; i < count; i++) {
      final cx = (i + 0.5) * scallopW;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, 1.5), radius: scallopW * 0.48),
        0,
        math.pi,
        false,
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Paints delicate warm-gold (#D7C9AD) leaf/dot accents in the 4 corners of a card.
class CornerFiligreeDecoration extends StatelessWidget {
  final Widget child;

  const CornerFiligreeDecoration({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: const _CornerFiligreePainter(), child: child);
  }
}

class _CornerFiligreePainter extends CustomPainter {
  const _CornerFiligreePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = TruckArtColors.cornerFiligree.withValues(alpha: 0.72)
      ..style = PaintingStyle.fill;

    const inset = 7.0;
    _drawCornerMotif(canvas, const Offset(inset, inset), 1, 1, paint);
    _drawCornerMotif(canvas, Offset(size.width - inset, inset), -1, 1, paint);
    _drawCornerMotif(canvas, Offset(inset, size.height - inset), 1, -1, paint);
    _drawCornerMotif(
      canvas,
      Offset(size.width - inset, size.height - inset),
      -1,
      -1,
      paint,
    );
  }

  void _drawCornerMotif(
    Canvas canvas,
    Offset corner,
    double dirX,
    double dirY,
    Paint paint,
  ) {
    // Corner dot + two tiny folk-art tear leaves extending along the edges.
    canvas.drawCircle(corner, 1.5, paint);

    canvas.save();
    canvas.translate(corner.dx + dirX * 5.5, corner.dy + dirY * 1.2);
    canvas.rotate(dirX * dirY * 0.2);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 5.5, height: 2.3),
      paint,
    );
    canvas.restore();

    canvas.save();
    canvas.translate(corner.dx + dirX * 1.2, corner.dy + dirY * 5.5);
    canvas.rotate(dirX * dirY * 1.35);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 5.5, height: 2.3),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Decorative Pakistani folk-art floral flourish flanking the "WTFood" wordmark.
class WordmarkFloralFlourish extends StatelessWidget {
  final bool mirrored;

  const WordmarkFloralFlourish({super.key, this.mirrored = false});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Transform.flip(
        flipX: mirrored,
        child: const SizedBox(
          width: 44,
          height: 44,
          child: CustomPaint(painter: _WordmarkFlourishPainter()),
        ),
      ),
    );
  }
}

class _WordmarkFlourishPainter extends CustomPainter {
  const _WordmarkFlourishPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final vinePaint = Paint()
      ..color = TruckArtColors.royalTeal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    // Curling teal vine arc.
    final vine = Path()
      ..moveTo(size.width * 0.85, size.height * 0.18)
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.10,
        size.width * 0.22,
        size.height * 0.56,
      )
      ..quadraticBezierTo(
        size.width * 0.22,
        size.height * 0.82,
        size.width * 0.52,
        size.height * 0.78,
      );
    canvas.drawPath(vine, vinePaint);

    // Hot-pink & marigold petals near upper corner.
    final pinkPaint = Paint()..color = TruckArtColors.hotPink;
    final marigoldPaint = Paint()..color = TruckArtColors.marigoldOrange;
    final goldPaint = Paint()..color = TruckArtColors.goldenYellow;

    final flowerCenter = Offset(size.width * 0.34, size.height * 0.24);
    for (var i = 0; i < 5; i++) {
      final a = i * (2 * math.pi / 5);
      canvas.drawCircle(
        Offset(
          flowerCenter.dx + 4.2 * math.cos(a),
          flowerCenter.dy + 4.2 * math.sin(a),
        ),
        2.2,
        i.isEven ? pinkPaint : marigoldPaint,
      );
    }
    canvas.drawCircle(flowerCenter, 2.0, goldPaint);

    // Small gold 4-point sparkle accent.
    _drawFourPointStar(
      canvas,
      Offset(size.width * 0.74, size.height * 0.74),
      3.8,
      goldPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Full-width Truck-Art primary CTA button:
/// - Royal Teal (#0B6E73) surface (height: 56, borderRadius: 16)
/// - Golden Yellow (#F4A21A, 2px) outer border
/// - Painted Hot Pink (#E91E63) scalloped inner trim along top & bottom edges
/// - Gold sparkle/diamond accents on left and right ends
class TruckArtCtaButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  const TruckArtCtaButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: !isLoading,
      label: isLoading ? 'Generating recipe, please wait' : 'Generate Recipe',
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: isLoading
              ? TruckArtColors.royalTeal.withValues(alpha: 0.85)
              : TruckArtColors.royalTeal,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: TruckArtColors.goldenYellow, width: 2.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x260B6E73),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13.8),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isLoading ? null : onPressed,
              child: CustomPaint(
                painter: const _TruckArtButtonTrimPainter(),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: isLoading
                        ? const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.3,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  'Chef is thinking of a desi recipe...',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Text(
                            label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TruckArtButtonTrimPainter extends CustomPainter {
  const _TruckArtButtonTrimPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final pinkFill = Paint()..color = TruckArtColors.hotPink;
    final goldStroke = Paint()
      ..color = TruckArtColors.goldenYellow
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    final goldFill = Paint()..color = TruckArtColors.goldenYellow;

    // Repeating Hot Pink scalloped inner trim along top and bottom edges.
    final scallopCount = (size.width / 16).round().clamp(10, 40);
    final sw = size.width / scallopCount;
    final r = sw * 0.48;

    for (var i = 0; i < scallopCount; i++) {
      final cx = (i + 0.5) * sw;

      // Top hanging pink scallop.
      final topRect = Rect.fromCircle(center: Offset(cx, 0), radius: r * 0.85);
      canvas.drawArc(topRect, 0, math.pi, true, pinkFill);
      canvas.drawArc(topRect, 0, math.pi, false, goldStroke);

      // Bottom rising pink scallop.
      final bottomRect = Rect.fromCircle(
        center: Offset(cx, size.height),
        radius: r * 0.85,
      );
      canvas.drawArc(bottomRect, math.pi, math.pi, true, pinkFill);
      canvas.drawArc(bottomRect, math.pi, math.pi, false, goldStroke);
    }

    // Left and right gold sparkle/diamond clusters.
    final midY = size.height / 2;
    _drawFourPointStar(canvas, Offset(20, midY), 5.5, goldFill);
    _drawFourPointStar(canvas, Offset(11, midY - 9), 2.8, goldFill);
    _drawFourPointStar(canvas, Offset(12, midY + 9), 2.8, pinkFill);
    canvas.drawCircle(Offset(29, midY - 8), 1.4, goldFill);
    canvas.drawCircle(Offset(29, midY + 8), 1.4, goldFill);

    final rightX = size.width;
    _drawFourPointStar(canvas, Offset(rightX - 20, midY), 5.5, goldFill);
    _drawFourPointStar(canvas, Offset(rightX - 11, midY - 9), 2.8, goldFill);
    _drawFourPointStar(canvas, Offset(rightX - 12, midY + 9), 2.8, pinkFill);
    canvas.drawCircle(Offset(rightX - 29, midY - 8), 1.4, goldFill);
    canvas.drawCircle(Offset(rightX - 29, midY + 8), 1.4, goldFill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
