import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/particles.dart';

final _rand = Random();

void spawnBurst(
  World world,
  Vector2 position,
  Color color, {
  int count = 14,
  double speed = 220,
  double lifespan = 0.55,
  double gravityY = 500,
}) {
  world.add(
    ParticleSystemComponent(
      position: position,
      particle: Particle.generate(
        count: count,
        lifespan: lifespan,
        generator: (i) {
          final angle = _rand.nextDouble() * pi * 2;
          final mag = speed * (0.4 + _rand.nextDouble() * 0.6);
          return AcceleratedParticle(
            acceleration: Vector2(0, gravityY),
            speed: Vector2(cos(angle), sin(angle)) * mag,
            position: Vector2.zero(),
            child: CircleParticle(
              radius: 2 + _rand.nextDouble() * 2.5,
              paint: Paint()..color = color,
            ),
          );
        },
      ),
    ),
  );
}
