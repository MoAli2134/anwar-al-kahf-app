import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/models.dart';

/// Colours of the printed-mushaf page look (v1.2.2), matched to the
/// reference picture Mohamed sent: warm cream page, gold-brown
/// ornament lines, warm near-black ink.
class MushafColors {
  static const Color cream = Color(0xFFFBF6EA);
  static const Color ink = Color(0xFF211A10);
  static const Color goldLine = Color(0xFFB08D4A);
  static const Color petalLight = Color(0xFFE9D8AC);
  static const Color petalDeep = Color(0xFFD9BE7E);
  static const Color numberInk = Color(0xFF4A3814);
}

/// Floral medallion verse-end marker, like the printed mushaf in the
/// reference picture: layered gold petals around the verse number.
/// Drawn with [CustomPaint] so it stays crisp at any page font size.
class VerseMedallion extends StatelessWidget {
  final int verse;
  final double size;
  const VerseMedallion({super.key, required this.verse, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: const _MedallionPainter(withCentre: true),
          ),
          Text(
            arabicIndic(verse),
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: 'ScheherazadeNew',
              fontWeight: FontWeight.w600,
              // Three-digit numbers (١٠٠-١١٠) shrink to stay inside
              // the medallion's inner circle.
              fontSize: size * (verse >= 100 ? 0.36 : 0.45),
              height: 1.0,
              color: MushafColors.numberInk,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small floral ornament used at the ends of the header cartouche and
/// the footer page-number frame, as in the reference picture.
class OrnamentMedallion extends StatelessWidget {
  final double size;
  const OrnamentMedallion({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: const _MedallionPainter(withCentre: false),
    );
  }
}

class _MedallionPainter extends CustomPainter {
  /// True for verse markers (open centre for the number); false for
  /// cartouche/footer ornaments (filled centre with a small diamond).
  final bool withCentre;
  const _MedallionPainter({required this.withCentre});

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final strokeWidth = math.max(0.7, size.width * 0.028);

    // Two layers of eight petals, offset by half a step, like the
    // rosette markers in the printed mushaf.
    _petals(canvas, centre, r,
        rotation: math.pi / 8,
        length: 0.97,
        width: 0.30,
        fill: MushafColors.petalDeep,
        strokeWidth: strokeWidth);
    _petals(canvas, centre, r,
        rotation: 0,
        length: 1.0,
        width: 0.34,
        fill: MushafColors.petalLight,
        strokeWidth: strokeWidth);

    // Inner circle.
    final innerR = r * 0.62;
    canvas.drawCircle(
      centre,
      innerR,
      Paint()..color = MushafColors.cream,
    );
    canvas.drawCircle(
      centre,
      innerR,
      Paint()
        ..color = MushafColors.goldLine
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (!withCentre) {
      // Small diamond heart for cartouche/footer ornaments.
      final d = innerR * 0.52;
      final path = Path()
        ..moveTo(centre.dx, centre.dy - d)
        ..lineTo(centre.dx + d * 0.72, centre.dy)
        ..lineTo(centre.dx, centre.dy + d)
        ..lineTo(centre.dx - d * 0.72, centre.dy)
        ..close();
      canvas.drawPath(path, Paint()..color = MushafColors.petalDeep);
      canvas.drawPath(
        path,
        Paint()
          ..color = MushafColors.goldLine
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
    }
  }

  void _petals(
    Canvas canvas,
    Offset centre,
    double r, {
    required double rotation,
    required double length,
    required double width,
    required Color fill,
    required double strokeWidth,
  }) {
    final fillPaint = Paint()..color = fill;
    final strokePaint = Paint()
      ..color = MushafColors.goldLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (var i = 0; i < 8; i++) {
      final angle = rotation + i * math.pi / 4;
      final dir = Offset(math.cos(angle), math.sin(angle));
      final perp = Offset(-dir.dy, dir.dx);
      final base = centre + dir * (r * 0.30);
      final tip = centre + dir * (r * length);
      final mid = centre + dir * (r * 0.68);
      final left = mid + perp * (r * width);
      final right = mid - perp * (r * width);
      final path = Path()
        ..moveTo(base.dx, base.dy)
        ..quadraticBezierTo(left.dx, left.dy, tip.dx, tip.dy)
        ..quadraticBezierTo(right.dx, right.dy, base.dx, base.dy)
        ..close();
      canvas.drawPath(path, fillPaint);
      canvas.drawPath(path, strokePaint);
    }
  }

  @override
  bool shouldRepaint(_MedallionPainter oldDelegate) =>
      oldDelegate.withCentre != withCentre;
}
