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

  /// Track that is currently playing through [FlameAudio.bgm].
  String? _currentBgm;

  /// Track that *should* be playing for the active theme. Kept separate from
  /// [_currentBgm] so that muting/unmuting or starting the game while muted
  /// still resumes the correct song.
  String? _desiredBgm;

  // Short SFX go through fixed-size pools. Calling `FlameAudio.play()` directly
  // spins up a brand new low-level audio player on every single shot and never
  // frees them fast enough; after a few hundred coins the platform hits its
  // simultaneous-player limit and *all* audio (BGM included) silently stops -
  // that's the "sound auto-off after playing a while" bug. A pool recycles a
  // small, bounded set of players instead.
  AudioPool? _coinPool;
  AudioPool? _crashPool;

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
      _coinPool = await FlameAudio.createPool(
        'coin.wav',
        minPlayers: 2,
        maxPlayers: 6,
      );
      _crashPool = await FlameAudio.createPool(
        'crash.wav',
        minPlayers: 1,
        maxPlayers: 2,
      );
      _ready = true;
      // A track may have been requested while we were still loading.
      await _syncBgm();
    } catch (_) {
      // Audio unavailable on this platform/device - game still works silently.
      _ready = false;
    }
  }

  Future<void> playBgm(ThemeType theme) async {
    _desiredBgm = kThemes[theme]!.bgmAsset;
    await _syncBgm();
  }

  Future<void> stopBgm() async {
    _desiredBgm = null;
    _currentBgm = null;
    try {
      await FlameAudio.bgm.stop();
    } catch (_) {}
  }

  Future<void> _syncBgm() async {
    if (!_ready || !musicOn || _desiredBgm == null) return;
    if (_currentBgm == _desiredBgm) return;
    final asset = _desiredBgm!;
    _currentBgm = asset;
    try {
      await FlameAudio.bgm.stop();
      await FlameAudio.bgm.play(asset, volume: 0.55);
    } catch (_) {
      _currentBgm = null;
    }
  }

  void setMusicOn(bool on) {
    musicOn = on;
    if (!on) {
      try {
        FlameAudio.bgm.pause();
      } catch (_) {}
      return;
    }
    // Turning music back on: resume the loaded track if it's still the right
    // one, otherwise (re)start the desired track from scratch.
    if (_currentBgm != null && _currentBgm == _desiredBgm) {
      try {
        FlameAudio.bgm.resume();
      } catch (_) {}
    } else {
      _syncBgm();
    }
  }

  void setSfxOn(bool on) => sfxOn = on;

  void playCoin() {
    if (!sfxOn || !_ready) return;
    try {
      _coinPool?.start(volume: 0.7);
    } catch (_) {}
  }

  void playCrash() {
    if (!sfxOn || !_ready) return;
    try {
      _crashPool?.start(volume: 0.9);
    } catch (_) {}
  }
}
