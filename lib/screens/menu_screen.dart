import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../audio/audio_manager.dart';
import '../res/assets_res.dart';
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 58, 20, 18),
                  child: Row(
                    children: [
                      // App logo on the left.
                      Expanded(
                        flex: 5,
                        child: Center(
                          child: _AnimatedLogo(controller: _controller),
                        ),
                      ),
                      const SizedBox(width: 20),
                      // Title + score + play on the right.
                      Expanded(
                        flex: 6,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'CYCLE BABY',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                                shadows: [Shadow(color: Colors.black45, blurRadius: 8, offset: Offset(0, 3))],
                              ),
                            ),
                            const Text(
                              'RUNNER',
                              style: TextStyle(
                                color: Color(0xFFFFC107),
                                fontSize: 26,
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

class _AnimatedLogo extends StatelessWidget {
  final AnimationController controller;
  const _AnimatedLogo({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final bob = math.sin(controller.value * math.pi * 2) * 6;
        return Transform.translate(offset: Offset(0, bob), child: child);
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260, maxHeight: 260),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 24, offset: const Offset(0, 10)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Image.asset(AssetsRes.TINY_WHEELS, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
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
