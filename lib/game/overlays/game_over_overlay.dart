import 'package:flutter/material.dart';

import '../../game/theme/game_theme.dart';
import '../../widgets/themed_button.dart';
import '../cycle_game.dart';

class GameOverOverlay extends StatelessWidget {
  final CycleGame game;
  const GameOverOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    final theme = kThemes[game.theme]!;
    return Container(
      color: Colors.black.withValues(alpha: 0.6),
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: GamePanel(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.sentiment_dissatisfied_rounded, color: Color(0xFFFF7043), size: 52),
              const SizedBox(height: 6),
              const Text(
                'CRASHED!',
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1),
              ),
              const SizedBox(height: 18),
              _StatRow(label: 'Score', value: '${game.score}'),
              const SizedBox(height: 8),
              _StatRow(
                label: game.isNewHighScore ? 'New High Score!' : 'High Score',
                value: '${game.highScore}',
                highlight: game.isNewHighScore,
              ),
              const SizedBox(height: 26),
              ThemedButton(
                label: 'Restart',
                icon: Icons.refresh_rounded,
                color: theme.uiAccent,
                onPressed: game.restart,
              ),
              const SizedBox(height: 14),
              ThemedButton(
                label: 'Theme Select',
                icon: Icons.map_rounded,
                color: const Color(0xFF7E57C2),
                onPressed: () => Navigator.of(context).pop(),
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

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  const _StatRow({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final color = highlight ? const Color(0xFFFFC107) : Colors.white;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: color.withValues(alpha: 0.85), fontSize: 16, fontWeight: FontWeight.w600)),
        Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w900)),
      ],
    );
  }
}
