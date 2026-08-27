import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../audio/audio_manager.dart';
import '../game/cycle_game.dart';
import '../game/overlays/game_over_overlay.dart';
import '../game/overlays/hud_overlay.dart';
import '../game/overlays/pause_overlay.dart';
import '../game/theme/game_theme.dart';

class GameScreen extends StatefulWidget {
  final ThemeType theme;
  const GameScreen({super.key, required this.theme});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final CycleGame _game;

  @override
  void initState() {
    super.initState();
    _game = CycleGame(theme: widget.theme);
  }

  @override
  void dispose() {
    AudioManager.instance.stopBgm();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = kThemes[widget.theme]!;
    return Scaffold(
      backgroundColor: theme.skyGradient.first,
      body: GameWidget(
        game: _game,
        overlayBuilderMap: {
          'HUD': (context, game) => HudOverlay(game: game as CycleGame),
          'Pause': (context, game) => PauseOverlay(game: game as CycleGame),
          'GameOver': (context, game) => GameOverOverlay(game: game as CycleGame),
        },
      ),
    );
  }
}
