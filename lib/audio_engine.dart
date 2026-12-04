import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

/// Thin wrapper around just_audio that keeps playback inside the selected
/// ayah range and exposes millisecond positions for word highlighting.
class AudioEngine {
  final AudioPlayer _player = AudioPlayer();

  final ValueNotifier<int> positionMs = ValueNotifier<int>(0);
  final ValueNotifier<bool> playing = ValueNotifier<bool>(false);
  final ValueNotifier<bool> buffering = ValueNotifier<bool>(false);
  final ValueNotifier<Duration?> duration = ValueNotifier<Duration?>(null);
  final ValueNotifier<String?> error = ValueNotifier<String?>(null);

  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<Duration?>? _durationSub;

  int _startMs = 0;
  int _endMs = 0;
  String? _loadedUrl;
  bool _disposed = false;

  AudioEngine() {
    _positionSub = _player.positionStream.listen((p) {
      if (_disposed) return;
      positionMs.value = p.inMilliseconds;
      if (_endMs > _startMs && p.inMilliseconds >= _endMs) {
        _player.pause();
        positionMs.value = _endMs;
      }
    });
    _stateSub = _player.playerStateStream.listen((state) {
      if (_disposed) return;
      playing.value = state.playing && state.processingState != ProcessingState.completed;
      buffering.value = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;
      if (state.processingState == ProcessingState.completed) {
        playing.value = false;
      }
    });
    _durationSub = _player.durationStream.listen((d) {
      if (_disposed) return;
      if (d != null) duration.value = d;
    });
  }

  Future<Duration?> load(
    String? url, {
    int startMs = 0,
    int endMs = 0,
    bool autoplay = false,
  }) async {
    error.value = null;
    if (url == null || url.trim().isEmpty) {
      await _player.stop();
      _loadedUrl = null;
      positionMs.value = 0;
      duration.value = null;
      return null;
    }
    _startMs = startMs;
    _endMs = endMs;
    if (_loadedUrl == url) {
      await seek(startMs);
      if (autoplay) await play();
      return _player.duration;
    }
    try {
      buffering.value = true;
      await _player.stop();
      await _player.setUrl(url);
      _loadedUrl = url;
      await seek(startMs);
      positionMs.value = startMs;
      if (autoplay) await play();
      return _player.duration;
    } catch (e) {
      error.value = 'Could not load the recitation audio.';
      _loadedUrl = null;
      return null;
    } finally {
      buffering.value = false;
    }
  }

  void setRange(int startMs, int endMs) {
    _startMs = startMs;
    _endMs = endMs;
    if (positionMs.value < startMs || positionMs.value > endMs) {
      seek(startMs);
    }
  }

  Future<void> play() async {
    if (_loadedUrl == null) return;
    final pos = positionMs.value;
    if (pos < _startMs || (_endMs > _startMs && pos >= _endMs)) {
      await seek(_startMs);
    }
    try {
      await _player.play();
    } catch (_) {
      error.value = 'Playback failed.';
    }
  }

  Future<void> pause() => _player.pause();

  Future<void> toggle() async {
    if (playing.value) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> seek(int ms) async {
    final clamped = _endMs > _startMs
        ? ms.clamp(_startMs, _endMs)
        : ms.clamp(0, 1 << 31);
    try {
      await _player.seek(Duration(milliseconds: clamped));
      positionMs.value = clamped;
    } catch (_) {}
  }

  Future<void> dispose() async {
    _disposed = true;
    await _positionSub?.cancel();
    await _stateSub?.cancel();
    await _durationSub?.cancel();
    await _player.dispose();
    positionMs.dispose();
    playing.dispose();
    buffering.dispose();
    duration.dispose();
    error.dispose();
  }
}
