import 'package:flutter/material.dart';

import '../../game/theme/game_theme.dart';
import '../../widgets/themed_button.dart';
import '../cycle_game.dart';

class PauseOverlay extends StatelessWidget {
  final CycleGame game;
  const PauseOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final theme = kThemes[game.theme]!;
    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: GamePanel(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.pause_circle_filled_rounded, color: Colors.white, size: 48),
              const SizedBox(height: 8),
              const Text(
                'PAUSED',
                style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1.5),
              ),
              const SizedBox(height: 24),
              ThemedButton(
                label: 'Resume',
                icon: Icons.play_arrow_rounded,
                color: theme.uiAccent,
                onPressed: game.togglePause,
              ),
              const SizedBox(height: 14),
              ThemedButton(
                label: 'Restart',
                icon: Icons.refresh_rounded,
                color: const Color(0xFF7E57C2),
                onPressed: () {
                  game.togglePause();
                  game.restart();
                },
              ),
              const SizedBox(height: 14),
              ThemedButton(
                label: 'Home',
                icon: Icons.home_rounded,
                color: const Color(0xFF546E7A),
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}
