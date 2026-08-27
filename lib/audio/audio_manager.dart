import 'package:flame_audio/flame_audio.dart';
import '../game/theme/game_theme.dart';

/// Thin wrapper around flame_audio so the rest of the app never touches
/// the audio package directly. Safe to call even if a device has no audio
/// output / audio fails to init (all calls are best-effort).
class AudioManager {
  AudioManager._();
  static final AudioManager instance = AudioManager._();

  bool musicOn = true;
  bool sfxOn = true;
  bool _ready = false;
  String? _currentBgm;

  Future<void> init() async {
    if (_ready) return;
    try {
      await FlameAudio.audioCache.loadAll(const [
        'coin.wav',
        'crash.wav',
        'bgm_beach.wav',
        'bgm_desert.wav',
        'bgm_winter.wav',
        'bgm_hot.wav',
      ]);
      _ready = true;
    } catch (_) {
      // Audio unavailable on this platform/device - game still works silently.
      _ready = false;
    }
  }

  Future<void> playBgm(ThemeType theme) async {
    final asset = kThemes[theme]!.bgmAsset;
    if (_currentBgm == asset) return;
    _currentBgm = asset;
    if (!musicOn || !_ready) return;
    try {
      await FlameAudio.bgm.stop();
      await FlameAudio.bgm.play(asset, volume: 0.55);
    } catch (_) {}
  }

  Future<void> stopBgm() async {
    _currentBgm = null;
    try {
      await FlameAudio.bgm.stop();
    } catch (_) {}
  }

  void setMusicOn(bool on) {
    musicOn = on;
    if (!on) {
      FlameAudio.bgm.pause();
    } else if (_currentBgm != null) {
      FlameAudio.bgm.resume();
    }
  }

  void setSfxOn(bool on) => sfxOn = on;

  void playCoin() {
    if (!sfxOn || !_ready) return;
    try {
      FlameAudio.play('coin.wav', volume: 0.7);
    } catch (_) {}
  }

  void playCrash() {
    if (!sfxOn || !_ready) return;
    try {
      FlameAudio.play('crash.wav', volume: 0.9);
    } catch (_) {}
  }
}
