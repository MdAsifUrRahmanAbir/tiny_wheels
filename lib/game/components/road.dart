import 'dart:ui';

import 'package:flame/components.dart';

import '../cycle_game.dart';
import '../theme/game_theme.dart';

class RoadComponent extends PositionComponent with HasGameReference<CycleGame> {
  final ThemeType themeType;
  late final ThemeData2 theme;
  double _dashOffset = 0;

  static const double dashTile = 60;

  RoadComponent(this.themeType) {
    theme = kThemes[themeType]!;
    priority = -5;
  }

  @override
  void update(double dt) {
    super.update(dt);
    _dashOffset = (_dashOffset + game.gameSpeed * dt) % dashTile;
  }

  @override
  void render(Canvas canvas) {
    final size = game.size;
    final top = game.groundY;
    final height = size.y - top;

    final roadRect = Rect.fromLTWH(0, top, size.x, height);
    canvas.drawRect(roadRect, Paint()..color = theme.groundEdgeColor);
    canvas.drawRect(Rect.fromLTWH(0, top, size.x, 10), Paint()..color = theme.groundEdgeColor.withValues(alpha: 0.9));
    canvas.drawRect(Rect.fromLTWH(0, top + 10, size.x, height - 10), Paint()..color = theme.roadColor);

    final dashPaint = Paint()..color = theme.roadLineColor.withValues(alpha: 0.8);
    final dashY = top + height * 0.5;
    for (double x = -_dashOffset; x < size.x + dashTile; x += dashTile) {
      canvas.drawRect(Rect.fromLTWH(x, dashY - 3, dashTile * 0.5, 6), dashPaint);
    }
  }
}
