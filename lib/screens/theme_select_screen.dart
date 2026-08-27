import 'package:flutter/material.dart';

import '../game/theme/game_theme.dart';
import 'game_screen.dart';

class ThemeSelectScreen extends StatelessWidget {
  const ThemeSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1330),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Choose a Mood',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 620;
                    return GridView.count(
                      crossAxisCount: isWide ? 4 : 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.85,
                      children: ThemeType.values.map((t) => _ThemeCard(type: t)).toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeCard extends StatefulWidget {
  final ThemeType type;
  const _ThemeCard({required this.type});

  @override
  State<_ThemeCard> createState() => _ThemeCardState();
}

class _ThemeCardState extends State<_ThemeCard> with SingleTickerProviderStateMixin {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = kThemes[widget.type]!;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => GameScreen(theme: widget.type)),
        );
      },
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 2),
            boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 14, offset: Offset(0, 6))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _ThemeThumbPainter(theme)),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withValues(alpha: 0.65)],
                    ),
                  ),
                  child: Text(
                    theme.label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeThumbPainter extends CustomPainter {
  final ThemeData2 theme;
  _ThemeThumbPainter(this.theme);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: theme.skyGradient,
        ).createShader(rect),
    );
    canvas.drawCircle(Offset(size.width * 0.72, size.height * 0.24), size.width * 0.11, Paint()..color = theme.sunMoonColor);

    final horizon = size.height * 0.68;
    final hillPath = Path()
      ..moveTo(0, horizon)
      ..quadraticBezierTo(size.width * 0.5, horizon - size.height * 0.16, size.width, horizon)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(hillPath, Paint()..color = theme.farColor);

    final groundRect = Rect.fromLTWH(0, horizon, size.width, size.height - horizon);
    canvas.drawRect(groundRect, Paint()..color = theme.roadColor);

    for (var i = 0; i < 3; i++) {
      final x = size.width * (0.15 + i * 0.32);
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x - 6, horizon - 26, 12, 26), const Radius.circular(5)),
        Paint()..color = theme.midColor,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ThemeThumbPainter oldDelegate) => oldDelegate.theme != theme;
}
