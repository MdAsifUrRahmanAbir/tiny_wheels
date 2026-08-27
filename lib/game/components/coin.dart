import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../cycle_game.dart';

class Coin extends PositionComponent with HasGameReference<CycleGame> {
  double _spinPhase;
  bool collected = false;

  Coin({required double x, required double y})
      : _spinPhase = x * 0.1,
        super(
          position: Vector2(x, y),
          size: Vector2(30, 30),
          anchor: Anchor.center,
        );

  @override
  void update(double dt) {
    super.update(dt);
    if (game.isGameOver || collected) return;
    position.x -= game.gameSpeed * dt;
    _spinPhase += dt * 6;
    if (position.x < -40) removeFromParent();
  }

  void collect() {
    if (collected) return;
    collected = true;
    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final squash = math.cos(_spinPhase).abs();
    final center = Offset(size.x / 2, size.y / 2);
    final r = size.x / 2;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(0.25 + 0.75 * squash, 1.0);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = Gradient.radial(
          Offset(-r * 0.3, -r * 0.35),
          r * 1.4,
          const [Color(0xFFFFF59D), Color(0xFFFFC107), Color(0xFFFF8F00)],
          const [0, 0.55, 1],
        ),
    );
    canvas.drawCircle(Offset.zero, r, Paint()
      ..color = const Color(0xFFFF8F00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5);
    canvas.drawCircle(Offset.zero, r * 0.55, Paint()..color = const Color(0xFFFFE082));
    // Small glossy highlight arc for a coin-like shine.
    canvas.drawArc(
      Rect.fromCircle(center: Offset(-r * 0.25, -r * 0.25), radius: r * 0.42),
      3.6,
      1.6,
      false,
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }
}
