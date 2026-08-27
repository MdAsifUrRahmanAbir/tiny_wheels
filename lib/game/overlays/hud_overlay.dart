import 'package:flutter/material.dart';

import '../cycle_game.dart';

class HudOverlay extends StatelessWidget {
  final CycleGame game;
  const HudOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ScoreChip(game: game),
            const Spacer(),
            _PauseButton(game: game),
          ],
        ),
      ),
    );
  }
}

class _ScoreChip extends StatelessWidget {
  final CycleGame game;
  const _ScoreChip({required this.game});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: game,
      builder: (context, _) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.stars_rounded, color: Color(0xFFFFC107), size: 16),
              const SizedBox(width: 5),
              Text(
                '${game.score}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 9),
              Icon(Icons.emoji_events_rounded, color: Colors.amber.shade200, size: 13),
              const SizedBox(width: 3),
              Text(
                '${game.highScore}',
                style: TextStyle(
                  color: Colors.amber.shade100,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PauseButton extends StatelessWidget {
  final CycleGame game;
  const _PauseButton({required this.game});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: game.togglePause,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.4),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: const Icon(Icons.pause_rounded, color: Colors.white, size: 19),
      ),
    );
  }
}
