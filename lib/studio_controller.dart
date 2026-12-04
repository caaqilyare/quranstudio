import 'dart:math';

import 'package:flutter/foundation.dart';

import 'audio_engine.dart';
import 'models.dart';
import 'quran_repository.dart';
import 'static_data.dart';
import 'surah_data.dart';

class StudioController extends ChangeNotifier {
  StudioConfig _config = const StudioConfig();
  final QuranRepository _repository = QuranRepository();
  final AudioEngine audio = AudioEngine();

  StudioData data = StudioData.empty;
  bool loading = false;
  String? error;
  String loadingStatus = '';

  final ValueNotifier<int?> previewTimeOverride = ValueNotifier<int?>(null);
  Uint8List? backgroundBytes;

  bool exporting = false;
  final ValueNotifier<double> exportProgressNotifier = ValueNotifier(0);
  final ValueNotifier<String> exportStatusNotifier = ValueNotifier('');
  String? exportError;
  String? lastExportPath;
  int exportQuality = 1080;
  int exportFps = 20;
  bool exportHardware = true;

  double get exportProgress => exportProgressNotifier.value;
  String get exportStatus => exportStatusNotifier.value;

  int _loadToken = 0;

  StudioConfig get config => _config;

  Surah get surah =>
      surahs.firstWhere((s) => s.number == _config.surahId, orElse: () => surahs.first);

  TranslationOption get translation => translationById(_config.translationId);

  Reciter get reciter => reciters.firstWhere(
        (r) => r.id == _config.reciterId,
        orElse: () => reciters.first,
      );

  int get displayMs => previewTimeOverride.value ?? audio.positionMs.value;

  int get rangeDurationMs => data.durationMs;

  double get progress {
    if (data.durationMs <= 0) return 0;
    final value = (displayMs - data.startMs) / data.durationMs;
    return value.clamp(0.0, 1.0);
  }

  Future<void> init() async {
    await reload();
  }

  void update(StudioConfig next, {bool reloadData = false}) {
    _config = next;
    notifyListeners();
    if (reloadData) reload();
  }

  void selectSurah(Surah s) {
    final end = min(s.verses, 7);
    update(
      _config.copyWith(surahId: s.number, verseStart: 1, verseEnd: end),
      reloadData: true,
    );
  }

  void setVerseRange(int start, int end) {
    final maxVerse = surah.verses;
    var from = start.clamp(1, maxVerse);
    var to = end.clamp(1, maxVerse);
    if (to < from) to = from;
    update(
      _config.copyWith(verseStart: from, verseEnd: to),
      reloadData: true,
    );
  }

  void randomizeSelection() {
    final random = Random();
    final s = surahs[random.nextInt(surahs.length)];
    final length = min(s.verses, 3 + random.nextInt(5));
    final from = 1 + random.nextInt(max(1, s.verses - length + 1));
    final to = min(s.verses, from + length - 1);
    update(
      _config.copyWith(
        surahId: s.number,
        verseStart: from,
        verseEnd: to,
      ),
      reloadData: true,
    );
  }

  void setTranslationLanguage(String code) {
    final options = translationsFor(code);
    if (options.isEmpty) return;
    update(
      _config.copyWith(
        translationLanguage: code,
        translationId: options.first.id,
      ),
      reloadData: true,
    );
  }

  void setTranslation(TranslationOption option) {
    update(
      _config.copyWith(
        translationLanguage: option.languageCode,
        translationId: option.id,
      ),
      reloadData: true,
    );
  }

  void setReciter(Reciter r) {
    update(
      _config.copyWith(audioSource: AudioSource.reciter, reciterId: r.id),
      reloadData: true,
    );
  }

  void setAudioSource(AudioSource source) {
    update(
      _config.copyWith(audioSource: source),
      reloadData: true,
    );
  }

  void setCustomAudio(String url) {
    update(
      _config.copyWith(
        audioSource: AudioSource.custom,
        customAudioUrl: url.trim().isEmpty ? null : url.trim(),
      ),
      reloadData: true,
    );
  }

  void setScript(ScriptMode script) {
    if (script == _config.script) return;
    update(_config.copyWith(script: script), reloadData: true);
  }

  void setBackgroundImageBytes(Uint8List bytes) {
    backgroundBytes = bytes;
    update(
      _config.copyWith(
        backgroundKind: BackgroundKind.image,
        clearBackgroundImage: true,
      ),
    );
  }

  void clearBackgroundImage() {
    backgroundBytes = null;
    update(_config.copyWith(clearBackgroundImage: true));
  }

  void setBackgroundUrl(String url) {
    backgroundBytes = null;
    update(
      _config.copyWith(
        backgroundKind: BackgroundKind.image,
        backgroundImage: url.trim(),
      ),
    );
  }

  void applyTheme(ThemePreset theme) {
    update(
      _config.copyWith(
        backgroundKind: BackgroundKind.gradient,
        backgroundStart: theme.background,
        backgroundEnd: theme.backgroundAlt,
        textColor: theme.text,
        highlightColor: theme.highlight,
        surahHeaderColor: theme.accent,
        bismillahColor: theme.accent,
        verseNumberColor: theme.verseNumber,
        translationColor: theme.translation,
        translationHighlightColor: theme.text,
      ),
    );
  }

  void applyQuranPreset(QuranStylePreset preset) {
    update(
      _config.copyWith(
        textColor: preset.text,
        highlightColor: preset.highlight,
        verseNumberColor: preset.verseNumber,
        textGlow: preset.glow,
      ),
    );
  }

  Future<void> reload() async {
    final token = ++_loadToken;
    loading = true;
    error = null;
    loadingStatus = 'Preparing your studio…';
    notifyListeners();

    try {
      StudioData loaded;
      if (_config.audioSource == AudioSource.custom) {
        final url = _config.customAudioUrl;
        if (url == null || url.isEmpty) {
          throw QuranException('Add an audio URL to use a custom recitation.');
        }
        loadingStatus = 'Loading your audio…';
        final duration = await audio.load(url);
        if (token != _loadToken) return;
        loadingStatus = 'Syncing the words…';
        loaded = await _repository.load(
          _config,
          customDurationMs: duration?.inMilliseconds,
        );
        if (token != _loadToken) return;
        data = loaded;
        audio.setRange(loaded.startMs, loaded.endMs);
      } else {
        loadingStatus = 'Fetching the ayahs…';
        loaded = await _repository.load(_config);
        if (token != _loadToken) return;
        data = loaded;
        loadingStatus = 'Loading the recitation…';
        await audio.load(
          loaded.audioUrl,
          startMs: loaded.startMs,
          endMs: loaded.endMs,
        );
        if (token != _loadToken) return;
      }
      error = null;
      if (audio.error.value != null) {
        error = audio.error.value;
      }
    } on QuranException catch (e) {
      if (token != _loadToken) return;
      data = StudioData.empty;
      error = e.message;
    } catch (e) {
      if (token != _loadToken) return;
      debugPrint('Quran Studio load failed: $e');
      data = StudioData.empty;
      error = 'Something went wrong while loading the ayahs.';
    } finally {
      if (token == _loadToken) {
        loading = false;
        loadingStatus = '';
        notifyListeners();
      }
    }
  }

  Future<void> togglePlayback() async {
    if (loading || data.verses.isEmpty) return;
    await audio.toggle();
  }

  Future<void> seekFraction(double fraction) async {
    if (data.durationMs <= 0) return;
    final ms = data.startMs + (data.durationMs * fraction).round();
    await audio.seek(ms);
  }

  void beginExport() {
    exporting = true;
    exportProgressNotifier.value = 0;
    exportStatusNotifier.value = 'Preparing frames…';
    exportError = null;
    lastExportPath = null;
    notifyListeners();
  }

  void setExportQuality(int quality) {
    exportQuality = quality;
    notifyListeners();
  }

  void setExportFps(int fps) {
    exportFps = fps;
    notifyListeners();
  }

  void setExportHardware(bool value) {
    exportHardware = value;
    notifyListeners();
  }

  void updateExport(double progress, String status) {
    exportProgressNotifier.value = progress.clamp(0.0, 1.0);
    exportStatusNotifier.value = status;
  }

  void finishExport(String path) {
    exporting = false;
    exportProgressNotifier.value = 1;
    exportStatusNotifier.value = 'Video ready';
    lastExportPath = path;
    previewTimeOverride.value = null;
    notifyListeners();
  }

  void failExport(String message) {
    exporting = false;
    exportError = message;
    exportStatusNotifier.value = 'Export failed';
    previewTimeOverride.value = null;
    notifyListeners();
  }

  void cancelExport() {
    exporting = false;
    exportStatusNotifier.value = 'Export cancelled';
    previewTimeOverride.value = null;
    notifyListeners();
  }

  @override
  void dispose() {
    audio.dispose();
    previewTimeOverride.dispose();
    exportProgressNotifier.dispose();
    exportStatusNotifier.dispose();
    super.dispose();
  }
}
