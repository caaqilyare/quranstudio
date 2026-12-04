import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';
import 'static_data.dart';

class QuranException implements Exception {
  final String message;
  QuranException(this.message);
  @override
  String toString() => message;
}

class QuranRepository {
  static const _base = 'api.quran.com';

  final Map<String, List<Verse>> _verseCache = {};
  final Map<String, _AudioFile?> _audioCache = {};
  final Map<String, Map<int, String>> _quranEncCache = {};

  Future<StudioData> load(
    StudioConfig config, {
    int? customDurationMs,
  }) async {
    final scriptField = config.script.apiField;
    final verseKey =
        '${config.surahId}-${config.translationId}-${config.script.name}';
    final audioKey = '${config.reciterId}-${config.surahId}';

    List<Verse>? cached = _verseCache[verseKey];
    _AudioFile? audio;
    if (config.audioSource == AudioSource.reciter) {
      if (_audioCache.containsKey(audioKey)) {
        audio = _audioCache[audioKey];
      } else {
        audio = await _fetchAudio(config.reciterId, config.surahId);
        _audioCache[audioKey] = audio;
      }
    }

    if (cached == null) {
      cached = await _fetchVerses(
        surahId: config.surahId,
        translation: translationById(config.translationId),
        language: config.translationLanguage,
        scriptField: scriptField,
      );
      _verseCache[verseKey] = cached;
    }

    if (cached.isEmpty) {
      throw QuranException('No verses returned for this surah.');
    }

    final start = (config.verseStart - 1).clamp(0, cached.length - 1);
    final end = config.verseEnd.clamp(start + 1, cached.length);
    final selected = cached.sublist(start, end);

    if (config.audioSource == AudioSource.reciter) {
      if (audio == null || audio.url.isEmpty) {
        throw QuranException(
          'Audio is not available for this reciter and surah.',
        );
      }
      final timings = <String, VerseTiming>{};
      for (final t in audio.timings) {
        timings[t.verseKey] = VerseTiming(
          startMs: t.startMs,
          endMs: t.endMs,
          segments: t.segments,
        );
      }
      final verses = selected.map((v) {
        return v.withTiming(timings[v.key]);
      }).toList();

      final first = verses.first.timing?.startMs;
      final last = verses.last.timing?.endMs;
      final startMs = first ?? 0;
      final endMs = (last ?? audio.durationMs) > startMs
          ? (last ?? audio.durationMs)
          : startMs + 30000;

      return StudioData(
        verses: verses,
        audioUrl: audio.url,
        startMs: startMs,
        endMs: endMs,
        audioDurationMs: audio.durationMs,
        isCustom: false,
      );
    }

    // Custom audio: spread the selected words evenly across the duration.
    final duration = (customDurationMs ?? 60000).clamp(3000, 7200000);
    final totalWords = selected.fold<int>(
      0,
      (sum, v) => sum + v.words.where((w) => !w.isEnd).length,
    );
    final perWord = totalWords == 0 ? duration : duration / totalWords;
    var cursor = 0.0;
    final timed = <Verse>[];
    for (final v in selected) {
      final segments = <List<int>>[];
      final words = v.words.where((w) => !w.isEnd).toList();
      final verseStart = cursor.round();
      for (final w in words) {
        final from = cursor.round();
        cursor += perWord;
        segments.add([w.position, from, cursor.round()]);
      }
      final verseEnd = words.isEmpty ? verseStart : cursor.round();
      timed.add(
        v.withTiming(
          VerseTiming(
            startMs: verseStart,
            endMs: verseEnd,
            segments: segments,
          ),
        ),
      );
    }

    return StudioData(
      verses: timed,
      audioUrl: config.customAudioUrl,
      startMs: 0,
      endMs: duration,
      audioDurationMs: duration,
      isCustom: true,
    );
  }

  Future<List<Verse>> _fetchVerses({
    required int surahId,
    required TranslationOption translation,
    required String language,
    required String scriptField,
  }) async {
    final isQuranEnc = translation.source == TranslationSource.quranEnc;
    // Always request a Quran.com translation so the text still renders if the
    // external provider is temporarily unavailable. For QuranEnc we ask for a
    // translation in the same language rather than English, so gaps are filled
    // with the right language (for example the Somali Basmala).
    final quranComId =
        isQuranEnc ? quranComTranslationIdFor(language) : translation.id;

    final uri = Uri.https(_base, '/api/v4/verses/by_chapter/$surahId', {
      'language': language,
      'words': 'true',
      'translations': '$quranComId',
      'fields': scriptField,
      'word_fields':
          '$scriptField,text_uthmani,text_indopak,code_v1,code_v2,page_number,location',
      'per_page': '300',
    });

    final externalFuture = isQuranEnc && translation.externalKey != null
        ? _fetchQuranEnc(translation.externalKey!, surahId)
        : Future<Map<int, String>?>.value(null);
    final responseFuture = _get(uri);

    final response = await responseFuture;
    final external = await externalFuture;
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final raw = (json['verses'] as List?) ?? const [];
    return raw.map((item) {
      final map = item as Map<String, dynamic>;
      final wordsJson = (map['words'] as List?) ?? const [];
      final words = wordsJson.map((w) {
        final wm = w as Map<String, dynamic>;
        final wordTranslation = wm['translation'];
        return QuranWord(
          position: _int(wm['position']),
          text: (wm['text_uthmani'] ?? wm['text'] ?? '').toString(),
          indopak: (wm['text_indopak'] ?? '').toString(),
          codeV1: (wm['code_v1'] ?? '').toString(),
          codeV2: (wm['code_v2'] ?? '').toString(),
          charType: (wm['char_type_name'] ?? 'word').toString(),
          translation: wordTranslation is Map
              ? (wordTranslation['text'] ?? '').toString()
              : '',
          page: _int(wm['page_number']),
        );
      }).toList();

      final verseNumber = _int(map['verse_number']);
      final translations = (map['translations'] as List?) ?? const [];
      final fallback = translations.isNotEmpty
          ? (translations.first as Map)['text']?.toString() ?? ''
          : '';
      var translationText = external?[verseNumber] ?? fallback;
      // A few QuranEnc Somali ayahs (notably Al-Fatiha 1:1) are stored in
      // English. Prefer the Quran.com translation of the same language then.
      if (language != 'en' &&
          translationText.trim().isNotEmpty &&
          _looksEnglish(translationText) &&
          fallback.trim().isNotEmpty) {
        translationText = fallback;
      }

      return Verse(
        id: _int(map['id']),
        number: verseNumber,
        key: (map['verse_key'] ?? '').toString(),
        text: (map[scriptField] ?? map['text_uthmani'] ?? '').toString(),
        translation: _cleanTranslation(translationText),
        words: words,
        timing: null,
      );
    }).toList();
  }

  /// Fetches a surah from QuranEnc and returns `ayah number -> translation`.
  Future<Map<int, String>?> _fetchQuranEnc(String key, int surahId) async {
    final cacheKey = '$key-$surahId';
    final cached = _quranEncCache[cacheKey];
    if (cached != null) return cached;
    try {
      final uri = Uri.https(
        'quranenc.com',
        '/api/v1/translation/sura/$key/$surahId',
      );
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 25));
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final raw = (json['result'] as List?) ?? const [];
      final result = <int, String>{};
      for (final item in raw) {
        final map = item as Map<String, dynamic>;
        final text = _cleanTranslation(
          (map['translation'] ?? '').toString(),
        );
        if (text.isNotEmpty) result[_int(map['aya'])] = text;
      }
      _quranEncCache[cacheKey] = result;
      return result;
    } catch (_) {
      // The caller falls back to the Quran.com translation.
      return null;
    }
  }

  Future<_AudioFile?> _fetchAudio(int reciterId, int surahId) async {
    final uri = Uri.https(
      _base,
      '/api/qdc/audio/reciters/$reciterId/audio_files',
      {'chapter': '$surahId', 'segments': 'true'},
    );
    final response = await _get(uri);
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final files = (json['audio_files'] as List?) ?? const [];
    if (files.isEmpty) return null;
    final file = files.first as Map<String, dynamic>;
    final timingsJson = (file['verse_timings'] as List?) ?? const [];
    final timings = timingsJson.map((t) {
      final tm = t as Map<String, dynamic>;
      final segmentsJson = (tm['segments'] as List?) ?? const [];
      final segments = segmentsJson
          .map(
            (s) => (s as List)
                .map((n) => _int(n))
                .toList(growable: false),
          )
          .toList(growable: false);
      return _AudioTiming(
        verseKey: (tm['verse_key'] ?? '').toString(),
        startMs: _int(tm['timestamp_from']),
        endMs: _int(tm['timestamp_to']),
        segments: segments,
      );
    }).toList();

    return _AudioFile(
      url: (file['audio_url'] ?? '').toString(),
      durationMs: _int(file['duration']),
      timings: timings,
    );
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw QuranException(
          'Quran.com returned ${response.statusCode}. Please try again.',
        );
      }
      return response;
    } on QuranException {
      rethrow;
    } catch (_) {
      throw QuranException(
        'Could not reach Quran.com. Check your internet connection.',
      );
    }
  }

  static int _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  /// True when a short translation looks like English prose. Used to detect
  /// untranslated ayahs in non-English QuranEnc datasets.
  static bool _looksEnglish(String text) {
    final lower = ' ${text.toLowerCase()} ';
    const markers = [
      ' the ',
      ' and ',
      ' of ',
      ' to ',
      ' in ',
      ' is ',
      ' with ',
      ' for ',
      ' that ',
      ' this ',
      ' who ',
      ' those ',
      ' most ',
      ' merciful ',
      ' praise ',
      ' lord ',
    ];
    var hits = 0;
    for (final marker in markers) {
      if (lower.contains(marker)) {
        hits++;
        if (hits >= 2) return true;
      }
    }
    return false;
  }

  static String _cleanTranslation(String input) {
    var text = input.replaceAll(RegExp(r'<sup[^>]*>.*?</sup>'), '');
    text = text.replaceAll(RegExp(r'<[^>]+>'), '');
    text = text
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&ldquo;', '“')
        .replaceAll('&rdquo;', '”')
        .replaceAll('&lsquo;', '‘')
        .replaceAll('&rsquo;', '’');
    // QuranEnc embeds footnote references such as [1] in the verse text.
    text = text.replaceAll(RegExp(r'\[\d+\]'), '');
    // Removing the markers can leave a space before punctuation.
    text = text.replaceAllMapped(
      RegExp(r'\s+([,.!?;:])'),
      (match) => match.group(1)!,
    );
    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}

class _AudioFile {
  final String url;
  final int durationMs;
  final List<_AudioTiming> timings;

  const _AudioFile({
    required this.url,
    required this.durationMs,
    required this.timings,
  });
}

class _AudioTiming {
  final String verseKey;
  final int startMs;
  final int endMs;
  final List<List<int>> segments;

  const _AudioTiming({
    required this.verseKey,
    required this.startMs,
    required this.endMs,
    required this.segments,
  });
}

extension on Verse {
  Verse withTiming(VerseTiming? timing) => Verse(
    id: id,
    number: number,
    key: key,
    text: text,
    translation: translation,
    words: words,
    timing: timing,
  );
}
