/// AudioManager — background music + SFX
library;

import 'package:audioplayers/audioplayers.dart';

class AudioManager {
  AudioManager._();
  static final AudioManager instance = AudioManager._();

  final AudioPlayer _bgm   = AudioPlayer();
  final AudioPlayer _sfx   = AudioPlayer();
  bool _initialized = false;
  double _bgmVolume = 0.4;
  double _sfxVolume = 0.8;

  Future<void> init() async {
    await _bgm.setReleaseMode(ReleaseMode.loop);
    _initialized = true;
  }

  Future<void> playBgm(String assetPath) async {
    if (!_initialized) return;
    await _bgm.stop();
    await _bgm.setVolume(_bgmVolume);
    await _bgm.play(AssetSource('audio/$assetPath'));
  }

  Future<void> playSfx(String assetPath) async {
    if (!_initialized) return;
    await _sfx.setVolume(_sfxVolume);
    await _sfx.play(AssetSource('audio/$assetPath'));
  }

  Future<void> stopBgm() async => await _bgm.stop();
  Future<void> pauseBgm() async => await _bgm.pause();
  Future<void> resumeBgm() async => await _bgm.resume();

  void setBgmVolume(double v) { _bgmVolume = v; _bgm.setVolume(v); }
  void setSfxVolume(double v) => _sfxVolume = v;

  void dispose() {
    _bgm.dispose();
    _sfx.dispose();
  }
}
