import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../audio/audio_manager.dart';
import '../services/score_service.dart';
import '../widgets/themed_button.dart';
import 'about_screen.dart';
import 'theme_select_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _highScore = 0;
  bool _musicOn = true;
  bool _sfxOn = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
    _musicOn = AudioManager.instance.musicOn;
    _sfxOn = AudioManager.instance.sfxOn;
    ScoreService.instance.getHighScore().then((v) {
      if (mounted) setState(() => _highScore = v);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF3949AB), Color(0xFF1A1330)],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(painter: _CloudsPainter(_controller.value)),
          ),
          SafeArea(
            child: Stack(
              children: [
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _AnimatedRider(controller: _controller),
                      const SizedBox(height: 6),
                      const Text(
                        'CYCLE BABY',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          shadows: [Shadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 3))],
                        ),
                      ),
                      const Text(
                        'RUNNER',
                        style: TextStyle(
                          color: Color(0xFFFFC107),
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 6,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD54F), size: 20),
                            const SizedBox(width: 6),
                            Text(
                              'Best: $_highScore',
                              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      ThemedButton(
                        label: 'PLAY',
                        icon: Icons.play_arrow_rounded,
                        color: const Color(0xFF00C853),
                        width: 240,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ThemeSelectScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  top: 10,
                  child: Row(
                    children: [
                      _ToggleIcon(
                        icon: _musicOn ? Icons.music_note_rounded : Icons.music_off_rounded,
                        active: _musicOn,
                        onTap: () {
                          setState(() => _musicOn = !_musicOn);
                          AudioManager.instance.setMusicOn(_musicOn);
                        },
                      ),
                      const SizedBox(width: 12),
                      _ToggleIcon(
                        icon: _sfxOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                        active: _sfxOn,
                        onTap: () {
                          setState(() => _sfxOn = !_sfxOn);
                          AudioManager.instance.setSfxOn(_sfxOn);
                        },
                      ),
                    ],
                  ),
                ),
                Positioned(
                  right: 14,
                  top: 10,
                  child: _ToggleIcon(
                    icon: Icons.info_outline_rounded,
                    active: false,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AboutScreen()),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleIcon extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;
  const _ToggleIcon({required this.icon, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: active ? Colors.white.withValues(alpha: 0.18) : Colors.black.withValues(alpha: 0.3),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _AnimatedRider extends StatelessWidget {
  final AnimationController controller;
  const _AnimatedRider({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final bob = math.sin(controller.value * math.pi * 6) * 4;
        return Transform.translate(
          offset: Offset(0, bob),
          child: SizedBox(
            width: 120,
            height: 104,
            child: CustomPaint(painter: _MiniRiderPainter(controller.value)),
          ),
        );
      },
    );
  }
}

class _MiniRiderPainter extends CustomPainter {
  final double t;
  _MiniRiderPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final wheelPaint = Paint()..color = const Color(0xFF263238);
    final rear = Offset(size.width * 0.28, size.height * 0.75);
    final front = Offset(size.width * 0.75, size.height * 0.75);
    canvas.drawCircle(rear, 16, wheelPaint);
    canvas.drawCircle(front, 16, wheelPaint);
    canvas.drawCircle(rear, 16, Paint()..color = const Color(0xFFB0BEC5)..style = PaintingStyle.stroke..strokeWidth = 2);
    canvas.drawCircle(front, 16, Paint()..color = const Color(0xFFB0BEC5)..style = PaintingStyle.stroke..strokeWidth = 2);

    final framePaint = Paint()
      ..color = const Color(0xFFE53935)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final seat = Offset(size.width * 0.42, size.height * 0.42);
    final pedal = Offset(size.width * 0.5, size.height * 0.68);
    final handlebar = Offset(size.width * 0.82, size.height * 0.46);
    canvas.drawLine(rear, pedal, framePaint);
    canvas.drawLine(pedal, seat, framePaint);
    canvas.drawLine(pedal, front, framePaint);
    canvas.drawLine(pedal, handlebar, framePaint);
    canvas.drawLine(seat, handlebar, framePaint);

    final torsoCenter = seat + const Offset(0, -18);

    // Leg connecting hip to pedal, so the rider reads as sitting on the bike.
    canvas.drawLine(
      torsoCenter + const Offset(-2, 13),
      pedal,
      Paint()
        ..color = const Color(0xFF1565C0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    // Arm connecting torso to handlebar.
    canvas.drawLine(
      torsoCenter + const Offset(9, 2),
      handlebar,
      Paint()
        ..color = const Color(0xFFFFC107)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: torsoCenter, width: 22, height: 26), const Radius.circular(8)),
      Paint()..color = const Color(0xFFFFC107),
    );
    final headCenter = torsoCenter + const Offset(3, -14);
    canvas.drawCircle(headCenter, 11, Paint()..color = const Color(0xFFFFD9B3));
    canvas.drawArc(
      Rect.fromCenter(center: headCenter + const Offset(0, -2), width: 24, height: 22),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFF1E88E5),
    );
  }

  @override
  bool shouldRepaint(covariant _MiniRiderPainter oldDelegate) => true;
}

class _CloudsPainter extends CustomPainter {
  final double t;
  _CloudsPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.08);
    for (var i = 0; i < 6; i++) {
      final x = ((t + i / 6) % 1.0) * (size.width + 140) - 70;
      final y = size.height * (0.08 + 0.1 * (i % 3));
      canvas.drawCircle(Offset(x, y), 30 + (i % 3) * 10, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CloudsPainter oldDelegate) => true;
}
