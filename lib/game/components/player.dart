import 'dart:math' as math;
import 'dart:ui';

import 'package:flame/components.dart';

import '../cycle_game.dart';
import 'particles.dart';

enum PlayerState { riding, jumping, sliding, crashed }

/// Baby-on-a-bicycle rider, fully hand-drawn in code (no image assets):
/// two rotating wheels, a pedaling leg cycle, torso/head/cap, and a
/// backpack with a peeking teddy bear - matching the color palette from
/// the reference concept art (blue cap, yellow shirt, red bike/backpack).
///
/// Collision uses a plain AABB (hitboxPosition/hitboxSize, in local space)
/// checked manually by [CycleGame] each frame - simpler and more explicit
/// than Flame's collision system for a single always-on-screen player.
class Player extends PositionComponent with HasGameReference<CycleGame> {
  // Low gravity + a matching lower launch speed keeps the peak height about
  // the same (~150) as a normal jump but stretches hang time a lot (~1.4s),
  // which is what actually determines how much *horizontal* road a jump
  // covers - so the jump reaches further forward without going higher.
  static const double gravity = 610;
  static const double jumpVelocity = -430;
  // Longer slide window => more horizontal ground covered per slide too.
  static const double slideDuration = 1.0;

  PlayerState state = PlayerState.riding;
  double velocityY = 0;
  double slideTimer = 0;
  double pedalPhase = 0;
  double tilt = 0;

  Vector2 hitboxPosition = Vector2(25, 22);
  Vector2 hitboxSize = Vector2(70, 78);

  static const double _wheelRadius = 17.0;

  Player()
      : super(
          size: Vector2(120, 100),
          anchor: Anchor.bottomCenter,
        );

  void _updateHitboxForState() {
    if (state == PlayerState.sliding) {
      hitboxSize = Vector2(85, 42);
      hitboxPosition = Vector2(17, 58);
    } else {
      hitboxSize = Vector2(70, 78);
      hitboxPosition = Vector2(25, 22);
    }
  }

  bool get isGrounded => state == PlayerState.riding || state == PlayerState.sliding;

  void jump() {
    if (state == PlayerState.crashed || state == PlayerState.jumping) return;
    state = PlayerState.jumping;
    velocityY = jumpVelocity;
    _updateHitboxForState();
  }

  void slide() {
    if (state != PlayerState.riding) return;
    state = PlayerState.sliding;
    slideTimer = slideDuration;
    _updateHitboxForState();
    spawnBurst(
      game.world,
      Vector2(position.x - 28, game.groundY - 4),
      const Color(0xFFBCAAA4),
      count: 7,
      speed: 90,
      lifespan: 0.3,
      gravityY: 200,
    );
  }

  void crash() {
    if (state == PlayerState.crashed) return;
    state = PlayerState.crashed;
    velocityY = 0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    final groundY = game.groundY;

    if (state == PlayerState.crashed) {
      tilt = math.min(0.9, tilt + dt * 3);
      return;
    }

    pedalPhase += dt * (2.5 + game.gameSpeed / 90);

    if (state == PlayerState.jumping) {
      velocityY += gravity * dt;
      position.y += velocityY * dt;
      tilt = (-velocityY / 900).clamp(-0.35, 0.35);
      if (position.y >= groundY) {
        position.y = groundY;
        velocityY = 0;
        state = PlayerState.riding;
        tilt = 0;
        _updateHitboxForState();
      }
    } else {
      position.y = groundY;
      tilt = 0;
      if (state == PlayerState.sliding) {
        slideTimer -= dt;
        if (slideTimer <= 0) {
          state = PlayerState.riding;
          _updateHitboxForState();
        }
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final crashed = state == PlayerState.crashed;
    final sliding = state == PlayerState.sliding;

    canvas.save();
    // Anchor bottomCenter => local (w/2, h) is ground contact point. The
    // bike is drawn with wheel centers at y=0 in its own local space, so
    // shifting up by exactly the wheel radius puts the wheel bottoms right
    // on that ground contact point (glued to the road) instead of floating
    // above it; only the rider's upper body ducks down for slide
    // (see _drawRider's `duck` offset) instead of the whole rig being
    // canvas-scaled, which would visibly lift the wheels off the ground.
    canvas.translate(size.x / 2, size.y);

    // Soft contact shadow, drawn flat on the road (before the tilt/rotate
    // below) so it never rotates with the bike - it just shrinks and fades
    // as the rider gets higher off the ground, which sells jump height.
    final heightAboveGround = (game.groundY - position.y).clamp(0.0, 200.0);
    final shadowT = (1 - heightAboveGround / 130).clamp(0.12, 1.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(0, heightAboveGround),
        width: 76 * shadowT,
        height: 14 * shadowT,
      ),
      Paint()
        ..color = const Color(0xFF000000).withValues(alpha: 0.30 * shadowT)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );

    canvas.rotate(crashed ? tilt * 1.6 : tilt);
    final bob = (state == PlayerState.riding) ? math.sin(pedalPhase * 2) * 2.5 : 0.0;
    canvas.translate(0, -_wheelRadius + bob);

    _drawBike(canvas, crashed: crashed);
    _drawRider(canvas, crashed: crashed, sliding: sliding);

    canvas.restore();
  }

  void _drawBike(Canvas canvas, {required bool crashed}) {
    const wheelR = _wheelRadius;
    final rear = const Offset(-32, 0);
    final front = const Offset(32, 0);
    final rimPaint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    for (final c in [rear, front]) {
      final tirePaint = Paint()
        ..shader = Gradient.radial(
          c + const Offset(-5, -6),
          wheelR * 1.5,
          const [Color(0xFF4E5A61), Color(0xFF1A2226)],
        );
      canvas.drawCircle(c, wheelR, tirePaint);
      canvas.drawCircle(c, wheelR, rimPaint);
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(crashed ? 0 : pedalPhase * 3.2);
      for (var s = 0; s < 3; s++) {
        final a = s * (math.pi / 3);
        canvas.drawLine(
          Offset.zero,
          Offset(math.cos(a), math.sin(a)) * wheelR,
          rimPaint,
        );
      }
      canvas.restore();
      canvas.drawCircle(c, 4, Paint()..color = const Color(0xFF90A4AE));
    }

    final framePaint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    const seat = Offset(-10, -34);
    const pedalAxle = Offset(-6, -4);
    const handlebarBase = Offset(28, -30);

    final frame = Path()
      ..moveTo(rear.dx, rear.dy)
      ..lineTo(pedalAxle.dx, pedalAxle.dy)
      ..lineTo(seat.dx, seat.dy)
      ..moveTo(pedalAxle.dx, pedalAxle.dy)
      ..lineTo(front.dx, front.dy)
      ..moveTo(pedalAxle.dx, pedalAxle.dy)
      ..lineTo(handlebarBase.dx, handlebarBase.dy)
      ..moveTo(seat.dx, seat.dy)
      ..lineTo(handlebarBase.dx - 4, handlebarBase.dy + 2);
    canvas.drawPath(frame, framePaint);

    // Handlebar
    canvas.drawLine(handlebarBase, handlebarBase + const Offset(6, -10), framePaint);
    // Seat post
    canvas.drawLine(seat, seat + const Offset(-2, -8), framePaint);
    canvas.drawOval(Rect.fromCenter(center: seat + const Offset(-4, -10), width: 16, height: 8), Paint()..color = const Color(0xFF3E2723));
  }

  static Offset _rotateAround(Offset p, Offset pivot, double angle) {
    final d = p - pivot;
    final s = math.sin(angle), c = math.cos(angle);
    return pivot + Offset(d.dx * c - d.dy * s, d.dx * s + d.dy * c);
  }

  void _drawRider(Canvas canvas, {required bool crashed, required bool sliding}) {
    const hip = Offset(-10, -40);
    const pedalAxle = Offset(-6, -4);
    const handlebar = Offset(30, -38);

    // Legs (pedaling) - always anchored at the hip/pedal axle so they read
    // correctly whether the upper body is upright or leaned into a slide.
    final legPaint = Paint()
      ..color = const Color(0xFF1565C0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 2; i++) {
      final phase = pedalPhase * 3.2 + (i == 0 ? 0 : math.pi);
      final pedal = pedalAxle + Offset(math.cos(phase), math.sin(phase)) * 13;
      final knee = Offset((hip.dx + pedal.dx) / 2, math.min(hip.dy, pedal.dy) - 6);
      final path = Path()
        ..moveTo(hip.dx, hip.dy)
        ..quadraticBezierTo(knee.dx, knee.dy, pedal.dx, pedal.dy);
      canvas.drawPath(path, legPaint);
      canvas.drawCircle(pedal, 4, Paint()..color = const Color(0xFFE53935));
    }

    // Sliding: lean the whole upper body (backpack/torso/head/cap) forward
    // and down over the handlebars for a low, aerodynamic tuck, pivoting at
    // the hip. This replaces a plain vertical "duck", which sank the torso
    // straight down into the wheels instead of producing a clean silhouette.
    final leanAngle = sliding ? 0.62 : 0.0;
    final pivot = Offset(hip.dx, hip.dy + 6);

    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(leanAngle);
    canvas.translate(-pivot.dx, -pivot.dy);

    // Backpack + teddy peek
    const backX = -20.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(backX - 10, -70, 20, 26), const Radius.circular(6)),
      Paint()..color = const Color(0xFFD32F2F),
    );
    canvas.drawCircle(const Offset(backX, -74), 8, Paint()..color = const Color(0xFF8D6E63));
    canvas.drawCircle(const Offset(backX, -74), 8, Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5);

    // Torso - subtle vertical gradient for a rounded, less flat look.
    const torsoRect = Rect.fromLTWH(-14, -70, 28, 32);
    canvas.drawRRect(
      RRect.fromRectAndRadius(torsoRect, const Radius.circular(10)),
      Paint()
        ..shader = Gradient.linear(
          torsoRect.topCenter,
          torsoRect.bottomCenter,
          const [Color(0xFFFFD54F), Color(0xFFFFA000)],
        ),
    );

    // Head
    const headCenter = Offset(14, -78);
    canvas.drawCircle(headCenter, 15, Paint()..color = const Color(0xFFFFD9B3));

    if (crashed) {
      final xPaint = Paint()
        ..color = const Color(0xFF3E2723)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(headCenter + const Offset(-6, -3), headCenter + const Offset(-2, 1), xPaint);
      canvas.drawLine(headCenter + const Offset(-2, -3), headCenter + const Offset(-6, 1), xPaint);
      canvas.drawLine(headCenter + const Offset(2, -3), headCenter + const Offset(6, 1), xPaint);
      canvas.drawLine(headCenter + const Offset(6, -3), headCenter + const Offset(2, 1), xPaint);
    } else {
      final eyePaint = Paint()..color = const Color(0xFF3E2723);
      canvas.drawCircle(headCenter + const Offset(4, -2), 1.8, eyePaint);
      canvas.drawCircle(headCenter + const Offset(-3, -2), 1.8, eyePaint);
      final smile = Path()
        ..moveTo(headCenter.dx - 3, headCenter.dy + 4)
        ..quadraticBezierTo(headCenter.dx + 2, headCenter.dy + 8, headCenter.dx + 7, headCenter.dy + 3);
      canvas.drawPath(smile, Paint()
        ..color = const Color(0xFF3E2723)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round);
    }

    // Cap - small gradient to match the torso's rounded shading.
    final capRect = Rect.fromCenter(center: headCenter + const Offset(0, -2), width: 32, height: 30);
    final capPaint = Paint()
      ..shader = Gradient.linear(
        capRect.topCenter,
        capRect.bottomCenter,
        const [Color(0xFF42A5F5), Color(0xFF1565C0)],
      );
    canvas.drawArc(capRect, math.pi, math.pi, true, capPaint);
    canvas.drawOval(
      Rect.fromCenter(center: headCenter + const Offset(15, -6), width: 18, height: 8),
      capPaint,
    );

    canvas.restore();

    // Arm: drawn last, connecting the (possibly leaned) shoulder point to
    // the handlebar, which always stays fixed on the bike frame.
    const handAttach = Offset(4, -60);
    final handPoint = sliding ? _rotateAround(handAttach, pivot, leanAngle) : handAttach;
    final armPaint = Paint()
      ..color = const Color(0xFFFFC107)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(handPoint, handlebar, armPaint);
  }
}
