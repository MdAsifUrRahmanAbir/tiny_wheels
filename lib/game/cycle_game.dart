import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show KeyEventResult;

import '../audio/audio_manager.dart';
import '../services/score_service.dart';
import 'components/coin.dart';
import 'components/obstacle.dart';
import 'components/parallax_background.dart';
import 'components/particles.dart';
import 'components/player.dart';
import 'components/road.dart';
import 'managers/spawner.dart';
import 'theme/game_theme.dart';

class CycleGame extends FlameGame with TapCallbacks, KeyboardEvents, ChangeNotifier {
  final ThemeType theme;
  CycleGame({required this.theme});

  static const double roadHeight = 60;
  static const double playerX = 150;
  static const double baseSpeed = 230;
  static const double maxSpeed = 560;
  static const double speedRampPerSecond = 5.5;

  late Player player;
  late Spawner spawner;
  late ParallaxBackgroundComponent background;
  late RoadComponent road;

  double gameSpeed = baseSpeed;
  double elapsed = 0;
  int score = 0;
  int highScore = 0;
  bool isGameOver = false;
  bool isPaused = false;
  bool _newHighScore = false;

  double _scoreCarry = 0;
  double _shakeTime = 0;
  final math.Random _rand = math.Random();

  double get groundY => size.y - roadHeight;
  bool get isNewHighScore => _newHighScore;

  @override
  Future<void> onLoad() async {
    super.onLoad();
    camera.viewfinder.anchor = Anchor.topLeft;
    camera.viewfinder.position = Vector2.zero();

    await AudioManager.instance.init();
    highScore = await ScoreService.instance.getHighScore();

    background = ParallaxBackgroundComponent(theme);
    road = RoadComponent(theme);
    player = Player()..position = Vector2(playerX, groundY);
    spawner = Spawner();

    world.addAll([background, road, player, spawner]);

    overlays.add('HUD');
    AudioManager.instance.playBgm(theme);
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isGameOver || isPaused) {
      _updateShake(dt);
      notifyListeners();
      return;
    }

    elapsed += dt;
    gameSpeed = math.min(maxSpeed, baseSpeed + elapsed * speedRampPerSecond);

    _scoreCarry += gameSpeed * dt * 0.045;
    if (_scoreCarry >= 1) {
      final add = _scoreCarry.floor();
      score += add;
      _scoreCarry -= add;
    }

    _checkCollisions();
    _updateShake(dt);
    notifyListeners();
  }

  void _updateShake(double dt) {
    if (_shakeTime > 0) {
      _shakeTime -= dt;
      final mag = (_shakeTime / 0.35).clamp(0.0, 1.0) * 10;
      camera.viewfinder.position = Vector2(
        (_rand.nextDouble() - 0.5) * mag,
        (_rand.nextDouble() - 0.5) * mag,
      );
      if (_shakeTime <= 0) {
        camera.viewfinder.position = Vector2.zero();
      }
    }
  }

  void _checkCollisions() {
    if (player.state == PlayerState.crashed) return;
    for (final child in world.children.toList()) {
      if (child is PillarObstacle || child is FloatingObstacle) {
        final obstacle = child as PositionComponent;
        if (_overlaps(player, obstacle)) {
          onCrash();
          return;
        }
      } else if (child is Coin && !child.collected) {
        if (_overlaps(player, child)) {
          onCoinCollected(child);
        }
      }
    }
  }

  bool _overlaps(Player p, PositionComponent obstacle) {
    final pRect = Rect.fromLTWH(
      p.position.x - p.size.x / 2 + p.hitboxPosition.x,
      p.position.y - p.size.y + p.hitboxPosition.y,
      p.hitboxSize.x,
      p.hitboxSize.y,
    );

    Rect oRect;
    if (obstacle is Coin) {
      oRect = Rect.fromLTWH(
        obstacle.position.x - obstacle.size.x / 2 + 3,
        obstacle.position.y - obstacle.size.y / 2 + 3,
        24,
        24,
      );
    } else if (obstacle.anchor == Anchor.bottomCenter) {
      oRect = Rect.fromLTWH(
        obstacle.position.x - obstacle.size.x / 2,
        obstacle.position.y - obstacle.size.y,
        obstacle.size.x,
        obstacle.size.y,
      );
    } else {
      oRect = Rect.fromLTWH(
        obstacle.position.x,
        obstacle.position.y,
        obstacle.size.x,
        obstacle.size.y,
      );
    }
    return pRect.overlaps(oRect);
  }

  void onCoinCollected(Coin coin) {
    coin.collect();
    score += 10;
    AudioManager.instance.playCoin();
    spawnBurst(world, coin.position.clone(), const Color(0xFFFFC107), count: 10, speed: 160, lifespan: 0.4);
  }

  Future<void> onCrash() async {
    if (isGameOver) return;
    isGameOver = true;
    player.crash();
    AudioManager.instance.playCrash();
    AudioManager.instance.stopBgm();
    _shakeTime = 0.35;
    spawnBurst(world, Vector2(player.position.x, player.position.y - 60), const Color(0xFF9E9E9E), count: 20, speed: 260, lifespan: 0.7);

    _newHighScore = await ScoreService.instance.submitScore(score);
    if (_newHighScore) highScore = score;

    await Future.delayed(const Duration(milliseconds: 500));
    overlays.remove('HUD');
    overlays.add('GameOver');
  }

  void restart() {
    for (final c in world.children.toList()) {
      if (c is PillarObstacle || c is FloatingObstacle || c is Coin) {
        c.removeFromParent();
      }
    }
    player.position = Vector2(playerX, groundY);
    player.state = PlayerState.riding;
    player.velocityY = 0;
    spawner.reset();

    score = 0;
    elapsed = 0;
    gameSpeed = baseSpeed;
    isGameOver = false;
    isPaused = false;
    _newHighScore = false;
    _scoreCarry = 0;
    camera.viewfinder.position = Vector2.zero();

    overlays.remove('GameOver');
    overlays.add('HUD');
    AudioManager.instance.playBgm(theme);
  }

  void togglePause() {
    if (isGameOver) return;
    isPaused = !isPaused;
    if (isPaused) {
      overlays.add('Pause');
    } else {
      overlays.remove('Pause');
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (isGameOver || isPaused) return;
    if (event.localPosition.y < size.y * 0.55) {
      player.jump();
    } else {
      player.slide();
    }
  }

  @override
  KeyEventResult onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    if (event is KeyDownEvent) {
      if (keysPressed.contains(LogicalKeyboardKey.keyP) ||
          keysPressed.contains(LogicalKeyboardKey.escape)) {
        togglePause();
      } else if (!isGameOver && !isPaused) {
        if (keysPressed.contains(LogicalKeyboardKey.arrowUp) ||
            keysPressed.contains(LogicalKeyboardKey.space)) {
          player.jump();
        } else if (keysPressed.contains(LogicalKeyboardKey.arrowDown)) {
          player.slide();
        }
      }
    }
    return KeyEventResult.handled;
  }
}
