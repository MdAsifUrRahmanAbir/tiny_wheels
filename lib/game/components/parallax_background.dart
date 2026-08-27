import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show Alignment, LinearGradient;

import '../cycle_game.dart';
import '../theme/game_theme.dart';

/// Fully procedural, theme-driven parallax background: sky gradient + sun,
/// far rolling hills, a mid-ground theme silhouette (palms / mesas / pines /
/// volcanoes), and near-ground decor - each layer scrolling at its own
/// speed for depth.
class ParallaxBackgroundComponent extends PositionComponent
    with HasGameReference<CycleGame> {
  final ThemeType themeType;
  late final ThemeData2 theme;

  double _farOffset = 0;
  double _midOffset = 0;
  double _nearOffset = 0;
  double _cloudOffset = 0;

  static const double farTile = 260;
  static const double midTile = 220;
  static const double nearTile = 150;
  static const double cloudTile = 320;

  ParallaxBackgroundComponent(this.themeType) {
    theme = kThemes[themeType]!;
    priority = -10;
  }

  double _hash(int i) {
    final v = math.sin(i * 12.9898 + themeType.index * 7.233) * 43758.5453;
    return v - v.floorToDouble();
  }

  @override
  void update(double dt) {
    super.update(dt);
    final speed = game.gameSpeed;
    _farOffset = (_farOffset + speed * 0.15 * dt) % farTile;
    _midOffset = (_midOffset + speed * 0.35 * dt) % midTile;
    _nearOffset = (_nearOffset + speed * 0.65 * dt) % nearTile;
    _cloudOffset = (_cloudOffset + speed * 0.08 * dt) % cloudTile;
  }

  @override
  void render(Canvas canvas) {
    final size = game.size;
    final horizon = game.groundY;

    // Sky
    final skyRect = Rect.fromLTWH(0, 0, size.x, horizon);
    canvas.drawRect(
      skyRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: theme.skyGradient,
        ).createShader(skyRect),
    );

    // Sun / moon with soft glow
    final sunCenter = Offset(size.x * 0.78, horizon * 0.22);
    canvas.drawCircle(sunCenter, 46, Paint()..color = theme.sunMoonColor.withValues(alpha: 0.25));
    canvas.drawCircle(sunCenter, 30, Paint()..color = theme.sunMoonColor);

    // Drifting clouds (subtle, all themes)
    for (double x = -_cloudOffset; x < size.x + cloudTile; x += cloudTile) {
      final i = ((x + _cloudOffset) / cloudTile).round();
      final y = horizon * (0.12 + 0.15 * _hash(i));
      _drawCloud(canvas, Offset(x, y), 26 + 14 * _hash(i + 50));
    }

    // Far hills
    for (double x = -_farOffset; x < size.x + farTile; x += farTile) {
      final i = ((x + _farOffset) / farTile).round();
      _drawHill(canvas, x, horizon, farTile, 0.55 + 0.25 * _hash(i), theme.farColor);
    }

    // Mid theme silhouette
    for (double x = -_midOffset; x < size.x + midTile; x += midTile) {
      final i = ((x + _midOffset) / midTile).round();
      _drawMidFeature(canvas, x, horizon, i);
    }

    // Near decor
    for (double x = -_nearOffset; x < size.x + nearTile; x += nearTile) {
      final i = ((x + _nearOffset) / nearTile).round();
      _drawNearDecor(canvas, x, horizon, i);
    }
  }

  void _drawCloud(Canvas canvas, Offset c, double r) {
    final paint = Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.55);
    canvas.drawCircle(c, r * 0.6, paint);
    canvas.drawCircle(c + Offset(r * 0.6, 4), r * 0.5, paint);
    canvas.drawCircle(c + Offset(-r * 0.6, 6), r * 0.45, paint);
  }

  void _drawHill(Canvas canvas, double x, double horizon, double tile, double heightFactor, Color color) {
    final h = horizon * 0.4 * heightFactor;
    final path = Path()
      ..moveTo(x - tile * 0.2, horizon)
      ..quadraticBezierTo(x + tile * 0.5, horizon - h, x + tile * 1.2, horizon);
    path.lineTo(x + tile * 1.2, horizon);
    path.close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.75));
  }

  void _drawMidFeature(Canvas canvas, double x, double horizon, int i) {
    final rnd = _hash(i);
    final color = theme.midColor;
    switch (themeType) {
      case ThemeType.beach:
        _drawPalm(canvas, x + midTile * (0.3 + 0.4 * rnd), horizon, color);
        break;
      case ThemeType.desert:
        _drawMesa(canvas, x, horizon, color, 60 + 40 * rnd);
        break;
      case ThemeType.winter:
        _drawPine(canvas, x + midTile * (0.3 + 0.4 * rnd), horizon, color, 55 + 25 * rnd);
        break;
      case ThemeType.hot:
        _drawVolcano(canvas, x + midTile * 0.5, horizon, color, 70 + 30 * rnd);
        break;
    }
  }

  void _drawPalm(Canvas canvas, double x, double horizon, Color color) {
    final trunkPaint = Paint()..color = const Color(0xFF7A5230);
    final trunkPath = Path()
      ..moveTo(x - 5, horizon)
      ..quadraticBezierTo(x + 14, horizon - 55, x + 4, horizon - 100)
      ..lineTo(x + 12, horizon - 100)
      ..quadraticBezierTo(x + 20, horizon - 50, x + 7, horizon);
    canvas.drawPath(trunkPath, trunkPaint);
    final frondPaint = Paint()..color = color;
    final top = Offset(x + 8, horizon - 100);
    for (var k = 0; k < 5; k++) {
      final angle = -math.pi / 2 + (k - 2) * 0.5;
      final end = top + Offset(math.cos(angle), math.sin(angle)) * 55;
      final path = Path()
        ..moveTo(top.dx, top.dy)
        ..quadraticBezierTo(top.dx + math.cos(angle) * 30, top.dy + math.sin(angle) * 30 - 10, end.dx, end.dy);
      canvas.drawPath(path, Paint()
        ..color = frondPaint.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round);
    }
  }

  void _drawMesa(Canvas canvas, double x, double horizon, Color color, double h) {
    final path = Path()
      ..moveTo(x, horizon)
      ..lineTo(x + 20, horizon - h)
      ..lineTo(x + 70, horizon - h)
      ..lineTo(x + 95, horizon)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  void _drawPine(Canvas canvas, double x, double horizon, Color color, double h) {
    final paint = Paint()..color = color;
    for (var k = 0; k < 3; k++) {
      final w = 34 - k * 8.0;
      final top = horizon - h + k * (h * 0.32);
      final bottom = top + h * 0.42;
      final path = Path()
        ..moveTo(x, top)
        ..lineTo(x - w / 2, bottom)
        ..lineTo(x + w / 2, bottom)
        ..close();
      canvas.drawPath(path, paint);
    }
    canvas.drawRect(Rect.fromLTWH(x - 3, horizon - 6, 6, 6), Paint()..color = const Color(0xFF5D4037));
  }

  void _drawVolcano(Canvas canvas, double x, double horizon, Color color, double h) {
    final path = Path()
      ..moveTo(x - 90, horizon)
      ..lineTo(x - 25, horizon - h)
      ..lineTo(x + 25, horizon - h)
      ..lineTo(x + 90, horizon)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawCircle(Offset(x, horizon - h + 6), 10, Paint()..color = const Color(0xFFFF7043));
    canvas.drawCircle(Offset(x, horizon - h + 6), 5, Paint()..color = const Color(0xFFFFEB3B));
  }

  void _drawNearDecor(Canvas canvas, double x, double horizon, int i) {
    final rnd = _hash(i + 900);
    if (rnd < 0.35) return; // sparse
    final color = theme.decorColor;
    final cx = x + nearTile * 0.5;
    switch (themeType) {
      case ThemeType.beach:
        canvas.drawOval(Rect.fromCenter(center: Offset(cx, horizon - 6), width: 34, height: 14), Paint()..color = color.withValues(alpha: 0.7));
        break;
      case ThemeType.desert:
        _drawCactus(canvas, cx, horizon, theme.decorColor);
        break;
      case ThemeType.winter:
        canvas.drawCircle(Offset(cx, horizon - 10), 12, Paint()..color = theme.decorAccent.withValues(alpha: 0.9));
        canvas.drawCircle(Offset(cx, horizon - 24), 8, Paint()..color = theme.decorAccent.withValues(alpha: 0.9));
        break;
      case ThemeType.hot:
        final path = Path()
          ..moveTo(cx - 14, horizon)
          ..lineTo(cx - 4, horizon - 22)
          ..lineTo(cx + 6, horizon - 6)
          ..lineTo(cx + 16, horizon)
          ..close();
        canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.8));
        break;
    }
  }

  void _drawCactus(Canvas canvas, double x, double horizon, Color color) {
    final paint = Paint()..color = color;
    final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(x - 6, horizon - 46, 12, 46), const Radius.circular(6));
    canvas.drawRRect(rrect, paint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 20, horizon - 30, 10, 22), const Radius.circular(5)), paint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + 10, horizon - 34, 10, 26), const Radius.circular(5)), paint);
  }
}
