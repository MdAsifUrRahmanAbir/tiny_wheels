import 'dart:math';

import 'package:flame/components.dart';

import '../components/coin.dart';
import '../components/obstacle.dart';
import '../cycle_game.dart';

/// Distance-based spawner for obstacles and coins. Uses world-space
/// distance (speed * dt accumulated) rather than a wall-clock timer so the
/// spacing between obstacles stays visually consistent as speed increases;
/// difficulty instead comes from the gap shrinking slowly over elapsed time
/// (clamped so a jump/slide is always still physically possible).
class Spawner extends Component with HasGameReference<CycleGame> {
  final _rand = Random();

  double _obstacleDist = 0;
  double _nextObstacleGap = 480;
  double _coinDist = 0;
  double _nextCoinGap = 260;

  static const double _baseMinGap = 420;
  static const double _baseMaxGap = 680;
  static const double _minGapFloor = 300;
  static const double _shrinkOverSeconds = 70;

  @override
  void update(double dt) {
    super.update(dt);
    if (game.isGameOver || game.isPaused) return;

    final travelled = game.gameSpeed * dt;
    _obstacleDist += travelled;
    _coinDist += travelled;

    if (_obstacleDist >= _nextObstacleGap) {
      _obstacleDist = 0;
      _spawnObstacle();
      _nextObstacleGap = _rollGap();
    }

    if (_coinDist >= _nextCoinGap) {
      _coinDist = 0;
      _spawnCoinPattern();
      _nextCoinGap = 220 + _rand.nextDouble() * 220;
    }
  }

  double _rollGap() {
    final t = (game.elapsed / _shrinkOverSeconds).clamp(0.0, 1.0);
    final minGap = _baseMinGap - (_baseMinGap - _minGapFloor) * t;
    final maxGap = _baseMaxGap - (_baseMaxGap - (_minGapFloor + 140)) * t;
    return minGap + _rand.nextDouble() * (maxGap - minGap);
  }

  void _spawnObstacle() {
    final size = game.size;
    final groundY = game.groundY;
    final variant = _rand.nextInt(3);
    final spawnX = size.x + 60;

    if (_rand.nextDouble() < 0.62) {
      final height = 60.0 + _rand.nextDouble() * 34;
      game.world.add(PillarObstacle(x: spawnX, groundY: groundY, variant: variant, height: height));
    } else {
      game.world.add(FloatingObstacle(x: spawnX, groundY: groundY, variant: variant));
    }
  }

  void _spawnCoinPattern() {
    final size = game.size;
    final groundY = game.groundY;
    final spawnX = size.x + 60;
    final pattern = _rand.nextInt(3);
    const coinGap = 34.0;

    switch (pattern) {
      case 0: // low row
        for (var i = 0; i < 5; i++) {
          game.world.add(Coin(x: spawnX + i * coinGap, y: groundY - 30));
        }
        break;
      case 1: // arc
        for (var i = 0; i < 6; i++) {
          final t = i / 5;
          final y = groundY - 40 - sin(t * pi) * 90;
          game.world.add(Coin(x: spawnX + i * coinGap, y: y));
        }
        break;
      default: // high row (rewards a jump)
        for (var i = 0; i < 4; i++) {
          game.world.add(Coin(x: spawnX + i * coinGap, y: groundY - 130));
        }
    }
  }

  void reset() {
    _obstacleDist = 0;
    _nextObstacleGap = _baseMaxGap;
    _coinDist = 0;
    _nextCoinGap = 300;
  }
}
