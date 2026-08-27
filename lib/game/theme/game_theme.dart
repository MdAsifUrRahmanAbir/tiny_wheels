import 'package:flutter/material.dart';

enum ThemeType { beach, desert, winter, hot }

class ThemeData2 {
  final ThemeType type;
  final String label;
  final String bgmAsset;

  // Sky
  final List<Color> skyGradient;
  final Color sunMoonColor;

  // Layers (far -> near)
  final Color farColor;
  final Color midColor;
  final Color nearColor;
  final Color decorColor;
  final Color decorAccent;

  // Ground
  final Color roadColor;
  final Color roadLineColor;
  final Color groundEdgeColor;

  // Misc
  final Color obstacleColor;
  final Color obstacleAccent;
  final Color uiAccent;

  const ThemeData2({
    required this.type,
    required this.label,
    required this.bgmAsset,
    required this.skyGradient,
    required this.sunMoonColor,
    required this.farColor,
    required this.midColor,
    required this.nearColor,
    required this.decorColor,
    required this.decorAccent,
    required this.roadColor,
    required this.roadLineColor,
    required this.groundEdgeColor,
    required this.obstacleColor,
    required this.obstacleAccent,
    required this.uiAccent,
  });
}

const Map<ThemeType, ThemeData2> kThemes = {
  ThemeType.beach: ThemeData2(
    type: ThemeType.beach,
    label: 'Beach',
    bgmAsset: 'bgm_beach.wav',
    skyGradient: [Color(0xFF4FC3F7), Color(0xFFB3E5FC)],
    sunMoonColor: Color(0xFFFFF176),
    farColor: Color(0xFF66BB6A),
    midColor: Color(0xFF29B6F6),
    nearColor: Color(0xFFFFE082),
    decorColor: Color(0xFF2E7D32),
    decorAccent: Color(0xFF8D6E63),
    roadColor: Color(0xFFD7B98E),
    roadLineColor: Color(0xFFFFFFFF),
    groundEdgeColor: Color(0xFFC49A6C),
    obstacleColor: Color(0xFF8D6E63),
    obstacleAccent: Color(0xFF5D4037),
    uiAccent: Color(0xFF00ACC1),
  ),
  ThemeType.desert: ThemeData2(
    type: ThemeType.desert,
    label: 'Desert',
    bgmAsset: 'bgm_desert.wav',
    skyGradient: [Color(0xFFFFB74D), Color(0xFFFFE0B2)],
    sunMoonColor: Color(0xFFFFF59D),
    farColor: Color(0xFFD8A65C),
    midColor: Color(0xFFC98A44),
    nearColor: Color(0xFFB9773A),
    decorColor: Color(0xFF6B8E4E),
    decorAccent: Color(0xFF8D6E3F),
    roadColor: Color(0xFFC9A66B),
    roadLineColor: Color(0xFFFFF3D6),
    groundEdgeColor: Color(0xFFA9793F),
    obstacleColor: Color(0xFF9E7B4F),
    obstacleAccent: Color(0xFF6D4C2A),
    uiAccent: Color(0xFFFF8A65),
  ),
  ThemeType.winter: ThemeData2(
    type: ThemeType.winter,
    label: 'Winter',
    bgmAsset: 'bgm_winter.wav',
    skyGradient: [Color(0xFF90CAF9), Color(0xFFE3F2FD)],
    sunMoonColor: Color(0xFFFFFFFF),
    farColor: Color(0xFFB0BEC5),
    midColor: Color(0xFF90A4AE),
    nearColor: Color(0xFFECEFF1),
    decorColor: Color(0xFF2E7D5C),
    decorAccent: Color(0xFFFFFFFF),
    roadColor: Color(0xFFCFD8DC),
    roadLineColor: Color(0xFF546E7A),
    groundEdgeColor: Color(0xFFB0BEC5),
    obstacleColor: Color(0xFF78909C),
    obstacleAccent: Color(0xFF37474F),
    uiAccent: Color(0xFF4FC3F7),
  ),
  ThemeType.hot: ThemeData2(
    type: ThemeType.hot,
    label: 'Hot Zone',
    bgmAsset: 'bgm_hot.wav',
    skyGradient: [Color(0xFFBF360C), Color(0xFFFF8A50)],
    sunMoonColor: Color(0xFFFFF176),
    farColor: Color(0xFF6D4C41),
    midColor: Color(0xFF5D4037),
    nearColor: Color(0xFF4E342E),
    decorColor: Color(0xFFD84315),
    decorAccent: Color(0xFFFF7043),
    roadColor: Color(0xFF3E2723),
    roadLineColor: Color(0xFFFF7043),
    groundEdgeColor: Color(0xFF2A1A17),
    obstacleColor: Color(0xFF4E342E),
    obstacleAccent: Color(0xFFFF5722),
    uiAccent: Color(0xFFFF5722),
  ),
};
