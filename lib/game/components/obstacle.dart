import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../cycle_game.dart';
import '../theme/game_theme.dart';

abstract class Obstacle extends PositionComponent with HasGameReference<CycleGame> {
  bool scored = false;

  Obstacle({required Vector2 position, required Vector2 size, required Anchor anchor})
      : super(position: position, size: size, anchor: anchor);

  @override
  void update(double dt) {
    super.update(dt);
    if (game.isGameOver) return;
    position.x -= game.gameSpeed * dt;
    if (position.x + size.x < -40) {
      removeFromParent();
    }
  }
}

/// Ground obstacle - player must JUMP over it.
class PillarObstacle extends Obstacle {
  final int variant;

  PillarObstacle({required double x, required double groundY, required this.variant, double width = 46, double height = 78})
      : super(position: Vector2(x, groundY), size: Vector2(width, height), anchor: Anchor.bottomCenter);

  @override
  void render(Canvas canvas) {
    final theme = kThemes[game.theme]!;
    final w = size.x, h = size.y;
    final base = Paint()
      ..shader = Gradient.linear(
        Offset(0, 0),
        Offset(w, h),
        [theme.obstacleColor.withValues(alpha: 1), theme.obstacleAccent],
        const [0, 1],
      );
    final accent = Paint()..color = theme.obstacleAccent;

    switch (variant % 3) {
      case 0: // crate
        final rect = Rect.fromLTWH(0, 0, w, h);
        canvas.drawRect(rect, base);
        canvas.drawRect(rect, Paint()..color = accent.color..style = PaintingStyle.stroke..strokeWidth = 3);
        canvas.drawLine(Offset(0, h * 0.5), Offset(w, h * 0.5), Paint()..color = accent.color..strokeWidth = 2);
        canvas.drawLine(Offset(w * 0.5, 0), Offset(w * 0.5, h), Paint()..color = accent.color..strokeWidth = 2);
        break;
      case 1: // boulder / ice-block / rock (rounded)
        final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), Radius.circular(w * 0.28));
        canvas.drawRRect(rrect, base);
        canvas.drawRRect(rrect, Paint()..color = accent.color..style = PaintingStyle.stroke..strokeWidth = 2.5);
        canvas.drawCircle(Offset(w * 0.35, h * 0.35), w * 0.1, Paint()..color = accent.color.withValues(alpha: 0.5));
        break;
      default: // theme signature spike/cone
        final path = Path()
          ..moveTo(0, h)
          ..lineTo(w * 0.5, 0)
          ..lineTo(w, h)
          ..close();
        canvas.drawPath(path, base);
        canvas.drawPath(path, Paint()..color = accent.color..style = PaintingStyle.stroke..strokeWidth = 2.5);
    }
  }
}

/// Airborne obstacle - player must SLIDE under it.
class FloatingObstacle extends Obstacle {
  final int variant;
  double _swingPhase;

  FloatingObstacle({required double x, required double groundY, required this.variant, double width = 52, double height = 46})
      : _swingPhase = x * 0.05,
        super(
          position: Vector2(x, groundY - 100),
          size: Vector2(width, height),
          anchor: Anchor.topLeft,
        );

  @override
  void update(double dt) {
    super.update(dt);
    _swingPhase += dt * 3;
  }

  @override
  void render(Canvas canvas) {
    final theme = kThemes[game.theme]!;
    final w = size.x, h = size.y;
    final sway = math.sin(_swingPhase) * 4;

    canvas.save();
    canvas.translate(sway, 0);

    // Chain to an implied ceiling anchor above the visible obstacle.
    final chainPaint = Paint()
      ..color = const Color(0xFF616161)
      ..strokeWidth = 3;
    canvas.drawLine(Offset(w / 2, -30), Offset(w / 2, h * 0.15), chainPaint);

    final base = Paint()
      ..shader = Gradient.linear(
        Offset(0, 0),
        Offset(0, h),
        [theme.obstacleColor, theme.obstacleAccent],
      );
    final accent = Paint()..color = theme.obstacleAccent;

    if (variant % 2 == 0) {
      // spiked ball
      final c = Offset(w / 2, h * 0.55);
      final r = math.min(w, h) * 0.4;
      canvas.drawCircle(c, r, base);
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        final p1 = c + Offset(math.cos(a), math.sin(a)) * r;
        final p2 = c + Offset(math.cos(a), math.sin(a)) * (r + 8);
        canvas.drawLine(p1, p2, Paint()..color = accent.color..strokeWidth = 3);
      }
    } else {
      // hanging log / beam
      final rrect = RRect.fromRectAndRadius(Rect.fromLTWH(0, h * 0.25, w, h * 0.4), const Radius.circular(8));
      canvas.drawRRect(rrect, base);
      canvas.drawRRect(rrect, Paint()..color = accent.color..style = PaintingStyle.stroke..strokeWidth = 2.5);
      for (var i = 1; i < 4; i++) {
        canvas.drawLine(
          Offset(w * i / 4, h * 0.25),
          Offset(w * i / 4, h * 0.65),
          Paint()..color = accent.color.withValues(alpha: 0.6)..strokeWidth = 1.5,
        );
      }
    }
    canvas.restore();
  }
}
