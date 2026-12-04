import 'package:flutter/material.dart';

/// A chapter of the Qur'an.
class Surah {
  final int number;
  final String name;
  final String arabic;
  final int verses;
  final bool bismillahPre;
  final String revelation;

  const Surah(
    this.number,
    this.name,
    this.arabic,
    this.verses,
    this.bismillahPre,
    this.revelation,
  );

  String get padded => number.toString().padLeft(3, '0');
}

class Reciter {
  final int id;
  final String name;

  const Reciter(this.id, this.name);
}

/// Where a translation comes from.
enum TranslationSource { quranCom, quranEnc }

class TranslationOption {
  final int id;
  final String languageCode;
  final String languageName;
  final String name;
  final TranslationSource source;

  /// The QuranEnc translation key, for example `somali_yacob`.
  final String? externalKey;

  const TranslationOption(
    this.id,
    this.languageCode,
    this.languageName,
    this.name, {
    this.source = TranslationSource.quranCom,
    this.externalKey,
  });

  String get providerLabel =>
      source == TranslationSource.quranEnc ? 'QuranEnc' : 'Quran.com';
}

enum AspectPreset { portrait, square, landscape }

extension AspectPresetX on AspectPreset {
  String get label => switch (this) {
    AspectPreset.portrait => '9:16',
    AspectPreset.square => '1:1',
    AspectPreset.landscape => '16:9',
  };

  double get ratio => switch (this) {
    AspectPreset.portrait => 9 / 16,
    AspectPreset.square => 1,
    AspectPreset.landscape => 16 / 9,
  };

  /// Logical design width used by all font sizes in the config.
  double get designWidth => switch (this) {
    AspectPreset.portrait => 1080,
    AspectPreset.square => 1080,
    AspectPreset.landscape => 1920,
  };

  Size get outputSize => switch (this) {
    AspectPreset.portrait => const Size(1080, 1920),
    AspectPreset.square => const Size(1080, 1080),
    AspectPreset.landscape => const Size(1920, 1080),
  };

  String get description => switch (this) {
    AspectPreset.portrait => 'Reels · TikTok · Shorts',
    AspectPreset.square => 'Instagram feed',
    AspectPreset.landscape => 'YouTube · desktop',
  };
}

enum VizMode { stream, page, single }

extension VizModeX on VizMode {
  String get label => switch (this) {
    VizMode.stream => 'Stream',
    VizMode.page => 'Page',
    VizMode.single => 'Single',
  };

  String get description => switch (this) {
    VizMode.stream => 'One flowing line that follows the reciter',
    VizMode.page => 'The whole ayah, wrapped like a page',
    VizMode.single => 'A few words at a time, large and focused',
  };
}

enum ScriptMode { uthmani, indopak }

extension ScriptModeX on ScriptMode {
  String get label => switch (this) {
    ScriptMode.uthmani => 'Uthmani',
    ScriptMode.indopak => 'IndoPak',
  };

  String get description => switch (this) {
    ScriptMode.uthmani => 'Standard Uthmani script · Amiri Quran',
    ScriptMode.indopak => 'Nastaleeq IndoPak script',
  };

  String get apiField => switch (this) {
    ScriptMode.uthmani => 'text_uthmani',
    ScriptMode.indopak => 'text_indopak',
  };
}

enum AudioSource { reciter, custom }

enum BackgroundKind { gradient, solid, image }

/// Decorative frames drawn over the video canvas.
enum FrameStyle { none, gold, neon, glass, ornate, cinema, player }

extension FrameStyleX on FrameStyle {
  String get label => switch (this) {
    FrameStyle.none => 'Clean',
    FrameStyle.gold => 'Gold',
    FrameStyle.neon => 'Neon',
    FrameStyle.glass => 'Glass',
    FrameStyle.ornate => 'Ornate',
    FrameStyle.cinema => 'Cinema',
    FrameStyle.player => 'Player',
  };

  String get description => switch (this) {
    FrameStyle.none => 'No frame — just the recitation',
    FrameStyle.gold => 'A refined golden border',
    FrameStyle.neon => 'Glowing gradient edges',
    FrameStyle.glass => 'Frosted glass frame',
    FrameStyle.ornate => 'Islamic corner ornaments',
    FrameStyle.cinema => 'Letterbox bars for a film look',
    FrameStyle.player => 'An MP3-player card with the ayah',
  };
}

/// Looks for the in-app recitation player.
enum PlayerStyle {
  glass,
  gold,
  neon,
  minimal,
  spotify,
  apple,
  soundcloud,
  youtube,
}

extension PlayerStyleX on PlayerStyle {
  String get label => switch (this) {
    PlayerStyle.glass => 'Glass',
    PlayerStyle.gold => 'Gold',
    PlayerStyle.neon => 'Neon',
    PlayerStyle.minimal => 'Minimal',
    PlayerStyle.spotify => 'Spotify',
    PlayerStyle.apple => 'Apple',
    PlayerStyle.soundcloud => 'SoundCloud',
    PlayerStyle.youtube => 'YT Music',
  };

  String get description => switch (this) {
    PlayerStyle.glass => 'Frosted, floating and soft',
    PlayerStyle.gold => 'Warm gold on deep black',
    PlayerStyle.neon => 'Vivid gradient glow',
    PlayerStyle.minimal => 'Clean and understated',
    PlayerStyle.spotify => 'Dark card, green accents, clean controls',
    PlayerStyle.apple => 'Big artwork with a warm pink glow',
    PlayerStyle.soundcloud => 'Orange energy with a live waveform',
    PlayerStyle.youtube => 'Round artwork and a bright red accent',
  };

  Color get accentColor => switch (this) {
    PlayerStyle.spotify => const Color(0xFF1DB954),
    PlayerStyle.apple => const Color(0xFFFA2D48),
    PlayerStyle.soundcloud => const Color(0xFFFF5500),
    PlayerStyle.youtube => const Color(0xFFFF0033),
    PlayerStyle.gold => const Color(0xFFE6C87A),
    PlayerStyle.neon => const Color(0xFF8B5CF6),
    PlayerStyle.glass => const Color(0xFFE6C87A),
    PlayerStyle.minimal => const Color(0xFFF4F4F5),
  };
}

/// Horizontal alignment used inside the player card.
enum PlayerAlign { left, center, right }

extension PlayerAlignX on PlayerAlign {
  String get label => switch (this) {
    PlayerAlign.left => 'Left',
    PlayerAlign.center => 'Centre',
    PlayerAlign.right => 'Right',
  };

  TextAlign get textAlign => switch (this) {
    PlayerAlign.left => TextAlign.left,
    PlayerAlign.center => TextAlign.center,
    PlayerAlign.right => TextAlign.right,
  };

  CrossAxisAlignment get crossAxis => switch (this) {
    PlayerAlign.left => CrossAxisAlignment.start,
    PlayerAlign.center => CrossAxisAlignment.center,
    PlayerAlign.right => CrossAxisAlignment.end,
  };
}

/// Ready-made looks for the translation text.
enum TranslationStyle { plain, elegant, bold, italic, capsule, spaced }

extension TranslationStyleX on TranslationStyle {
  String get label => switch (this) {
    TranslationStyle.plain => 'Plain',
    TranslationStyle.elegant => 'Elegant',
    TranslationStyle.bold => 'Bold',
    TranslationStyle.italic => 'Italic',
    TranslationStyle.capsule => 'Capsule',
    TranslationStyle.spaced => 'Spaced',
  };

  String get description => switch (this) {
    TranslationStyle.plain => 'Clean and readable',
    TranslationStyle.elegant => 'Soft italic with airy spacing',
    TranslationStyle.bold => 'Heavy and high contrast',
    TranslationStyle.italic => 'Classic italic subtitle',
    TranslationStyle.capsule => 'Text inside a glass capsule',
    TranslationStyle.spaced => 'Wide letter spacing for style',
  };

  FontWeight get weight => switch (this) {
    TranslationStyle.bold => FontWeight.w800,
    TranslationStyle.elegant => FontWeight.w500,
    TranslationStyle.italic => FontWeight.w600,
    _ => FontWeight.w600,
  };

  FontStyle get style =>
      this == TranslationStyle.elegant || this == TranslationStyle.italic
          ? FontStyle.italic
          : FontStyle.normal;

  double get letterSpacing => switch (this) {
    TranslationStyle.elegant => 0.6,
    TranslationStyle.spaced => 2.4,
    _ => 0,
  };

  double get height => this == TranslationStyle.spaced ? 1.55 : 1.35;

  bool get capsule => this == TranslationStyle.capsule;
}

enum TranslationHighlight { none, karaoke, word }

extension TranslationHighlightX on TranslationHighlight {
  String get label => switch (this) {
    TranslationHighlight.none => 'Normal',
    TranslationHighlight.karaoke => 'Karaoke',
    TranslationHighlight.word => 'Word',
  };
}

/// One word from the Qur'an.com words API.
class QuranWord {
  final int position;
  final String text;
  final String indopak;
  final String codeV1;
  final String codeV2;
  final String charType;
  final String translation;
  final int page;

  const QuranWord({
    required this.position,
    required this.text,
    required this.indopak,
    required this.codeV1,
    required this.codeV2,
    required this.charType,
    required this.translation,
    required this.page,
  });

  bool get isEnd => charType == 'end';

  String display(ScriptMode script) {
    if (script == ScriptMode.indopak && indopak.isNotEmpty) return indopak;
    return text;
  }
}

class VerseTiming {
  final int startMs;
  final int endMs;
  final List<List<int>> segments;

  const VerseTiming({
    required this.startMs,
    required this.endMs,
    required this.segments,
  });

  int? activeWordAt(int timeMs) {
    for (final s in segments) {
      if (s.length >= 3 && timeMs >= s[1] && timeMs < s[2]) return s[0];
    }
    return null;
  }

  /// The active word plus how far we are through it (0..1). Used for the
  /// smooth marquee highlight. Between words it stays on the last spoken word
  /// so the glow never jumps back to the start.
  ({int position, double progress})? activeWordProgressAt(int timeMs) {
    if (segments.isEmpty) return null;
    for (final s in segments) {
      if (s.length >= 3 && timeMs >= s[1] && timeMs < s[2]) {
        final span = s[2] - s[1];
        final progress = span <= 0
            ? 1.0
            : ((timeMs - s[1]) / span).clamp(0.0, 1.0);
        return (position: s[0], progress: progress);
      }
    }
    final first = segments.first;
    if (first.length >= 3 && timeMs < first[1]) {
      return (position: first[0], progress: 0.0);
    }
    List<int>? last;
    for (final s in segments) {
      if (s.length >= 3 && s[1] <= timeMs) last = s;
    }
    if (last != null) return (position: last[0], progress: 1.0);
    return null;
  }
}

class Verse {
  final int id;
  final int number;
  final String key;
  final String text;
  final String translation;
  final List<QuranWord> words;
  final VerseTiming? timing;

  const Verse({
    required this.id,
    required this.number,
    required this.key,
    required this.text,
    required this.translation,
    required this.words,
    required this.timing,
  });
}

class StudioData {
  final List<Verse> verses;
  final String? audioUrl;
  final int startMs;
  final int endMs;
  final int audioDurationMs;
  final bool isCustom;

  const StudioData({
    required this.verses,
    required this.audioUrl,
    required this.startMs,
    required this.endMs,
    required this.audioDurationMs,
    required this.isCustom,
  });

  static const empty = StudioData(
    verses: [],
    audioUrl: null,
    startMs: 0,
    endMs: 0,
    audioDurationMs: 0,
    isCustom: false,
  );

  int get durationMs => (endMs - startMs).clamp(0, 1 << 31);

  Verse? activeVerse(int timeMs) {
    if (verses.isEmpty) return null;
    return verses[activeVerseIndex(timeMs)];
  }

  int activeVerseIndex(int timeMs) {
    if (verses.isEmpty) return 0;
    var index = 0;
    for (var i = 0; i < verses.length; i++) {
      final t = verses[i].timing;
      if (t == null) continue;
      if (timeMs < t.startMs) break;
      index = i;
      if (timeMs < t.endMs) return i;
    }
    return index;
  }
}

class ThemePreset {
  final String name;
  final Color background;
  final Color backgroundAlt;
  final Color text;
  final Color highlight;
  final Color accent;
  final Color translation;
  final Color verseNumber;

  const ThemePreset({
    required this.name,
    required this.background,
    required this.backgroundAlt,
    required this.text,
    required this.highlight,
    required this.accent,
    required this.translation,
    required this.verseNumber,
  });
}

class GradientPreset {
  final String name;
  final Color start;
  final Color end;

  const GradientPreset(this.name, this.start, this.end);
}

/// A ready-made look for the Quran text colours and glow.
class QuranStylePreset {
  final String name;
  final Color text;
  final Color highlight;
  final Color verseNumber;
  final double glow;

  const QuranStylePreset(
    this.name,
    this.text,
    this.highlight,
    this.verseNumber,
    this.glow,
  );
}

class StudioConfig {
  final int surahId;
  final int verseStart;
  final int verseEnd;

  final AudioSource audioSource;
  final int reciterId;
  final String? customAudioUrl;

  final String translationLanguage;
  final int translationId;

  final ScriptMode script;
  final VizMode vizMode;
  final AspectPreset aspect;

  final double quranFontSize;
  final double quranTextY;
  final double wordSpacing;

  final Color textColor;
  final Color highlightColor;
  final Color verseNumberColor;
  final bool enableHighlight;
  final bool smoothHighlight;
  final double highlightSpread;

  final bool showSurahHeader;
  final Color surahHeaderColor;
  final double surahHeaderSize;
  final double surahHeaderY;

  final bool showBismillah;
  final Color bismillahColor;
  final double bismillahSize;
  final double bismillahY;

  final bool showTranslation;
  final Color translationColor;
  final Color translationHighlightColor;
  final TranslationHighlight translationHighlightMode;
  final double translationFontSize;
  final double translationY;

  final BackgroundKind backgroundKind;
  final Color backgroundStart;
  final Color backgroundEnd;
  final String? backgroundImage;
  final double backgroundImageOpacity;
  final double backgroundImageX;
  final double backgroundImageY;

  final FrameStyle frameStyle;
  final Color frameColor;

  final PlayerStyle playerStyle;
  final bool playerShowAyah;
  final bool playerShowTranslation;
  final bool playerShowQuran;
  final bool playerTranslationInside;
  final bool playerShowRemaining;
  final double playerY;
  final bool playerShowBrand;
  final String playerBrand;
  final PlayerAlign playerAlign;
  final double playerPadding;
  final double playerHeight;

  final TranslationStyle translationStyle;
  final double textGlow;

  const StudioConfig({
    this.surahId = 1,
    this.verseStart = 1,
    this.verseEnd = 7,
    this.audioSource = AudioSource.reciter,
    this.reciterId = 10,
    this.customAudioUrl,
    this.translationLanguage = 'so',
    this.translationId = 9001,
    this.script = ScriptMode.uthmani,
    this.vizMode = VizMode.single,
    this.aspect = AspectPreset.portrait,
    this.quranFontSize = 86,
    this.quranTextY = 52,
    this.wordSpacing = 4,
    this.textColor = const Color(0xFFFFFFFF),
    this.highlightColor = const Color(0xFFFACC15),
    this.verseNumberColor = const Color(0xFFE6C87A),
    this.enableHighlight = true,
    this.smoothHighlight = true,
    this.highlightSpread = 1.6,
    this.showSurahHeader = true,
    this.surahHeaderColor = const Color(0xFFE6C87A),
    this.surahHeaderSize = 16,
    this.surahHeaderY = 12,
    this.showBismillah = true,
    this.bismillahColor = const Color(0xFFE6C87A),
    this.bismillahSize = 50,
    this.bismillahY = 22,
    this.showTranslation = true,
    this.translationColor = const Color(0xFFE5E7EB),
    this.translationHighlightColor = const Color(0xFFFFFFFF),
    this.translationHighlightMode = TranslationHighlight.karaoke,
    this.translationFontSize = 34,
    this.translationY = 85,
    this.backgroundKind = BackgroundKind.gradient,
    this.backgroundStart = const Color(0xFF0B1D17),
    this.backgroundEnd = const Color(0xFF12352A),
    this.backgroundImage,
    this.backgroundImageOpacity = 0.55,
    this.backgroundImageX = 50,
    this.backgroundImageY = 50,
    this.frameStyle = FrameStyle.none,
    this.frameColor = const Color(0xFFE6C87A),
    this.playerStyle = PlayerStyle.glass,
    this.playerShowAyah = true,
    this.playerShowTranslation = true,
    this.playerShowQuran = true,
    this.playerTranslationInside = true,
    this.playerShowRemaining = true,
    this.playerY = 7,
    this.playerShowBrand = true,
    this.playerBrand = 'Ahluquran',
    this.playerAlign = PlayerAlign.center,
    this.playerPadding = 22,
    this.playerHeight = 1.0,
    this.translationStyle = TranslationStyle.plain,
    this.textGlow = 0.45,
  });

  StudioConfig copyWith({
    int? surahId,
    int? verseStart,
    int? verseEnd,
    AudioSource? audioSource,
    int? reciterId,
    String? customAudioUrl,
    bool clearCustomAudio = false,
    String? translationLanguage,
    int? translationId,
    ScriptMode? script,
    VizMode? vizMode,
    AspectPreset? aspect,
    double? quranFontSize,
    double? quranTextY,
    double? wordSpacing,
    Color? textColor,
    Color? highlightColor,
    Color? verseNumberColor,
    bool? enableHighlight,
    bool? smoothHighlight,
    double? highlightSpread,
    bool? showSurahHeader,
    Color? surahHeaderColor,
    double? surahHeaderSize,
    double? surahHeaderY,
    bool? showBismillah,
    Color? bismillahColor,
    double? bismillahSize,
    double? bismillahY,
    bool? showTranslation,
    Color? translationColor,
    Color? translationHighlightColor,
    TranslationHighlight? translationHighlightMode,
    double? translationFontSize,
    double? translationY,
    BackgroundKind? backgroundKind,
    Color? backgroundStart,
    Color? backgroundEnd,
    String? backgroundImage,
    bool clearBackgroundImage = false,
    double? backgroundImageOpacity,
    double? backgroundImageX,
    double? backgroundImageY,
    FrameStyle? frameStyle,
    Color? frameColor,
    PlayerStyle? playerStyle,
    bool? playerShowAyah,
    bool? playerShowTranslation,
    bool? playerShowQuran,
    bool? playerTranslationInside,
    bool? playerShowRemaining,
    double? playerY,
    bool? playerShowBrand,
    String? playerBrand,
    PlayerAlign? playerAlign,
    double? playerPadding,
    double? playerHeight,
    TranslationStyle? translationStyle,
    double? textGlow,
  }) {
    return StudioConfig(
      surahId: surahId ?? this.surahId,
      verseStart: verseStart ?? this.verseStart,
      verseEnd: verseEnd ?? this.verseEnd,
      audioSource: audioSource ?? this.audioSource,
      reciterId: reciterId ?? this.reciterId,
      customAudioUrl: clearCustomAudio
          ? null
          : (customAudioUrl ?? this.customAudioUrl),
      translationLanguage:
          translationLanguage ?? this.translationLanguage,
      translationId: translationId ?? this.translationId,
      script: script ?? this.script,
      vizMode: vizMode ?? this.vizMode,
      aspect: aspect ?? this.aspect,
      quranFontSize: quranFontSize ?? this.quranFontSize,
      quranTextY: quranTextY ?? this.quranTextY,
      wordSpacing: wordSpacing ?? this.wordSpacing,
      textColor: textColor ?? this.textColor,
      highlightColor: highlightColor ?? this.highlightColor,
      verseNumberColor: verseNumberColor ?? this.verseNumberColor,
      enableHighlight: enableHighlight ?? this.enableHighlight,
      smoothHighlight: smoothHighlight ?? this.smoothHighlight,
      highlightSpread: highlightSpread ?? this.highlightSpread,
      showSurahHeader: showSurahHeader ?? this.showSurahHeader,
      surahHeaderColor: surahHeaderColor ?? this.surahHeaderColor,
      surahHeaderSize: surahHeaderSize ?? this.surahHeaderSize,
      surahHeaderY: surahHeaderY ?? this.surahHeaderY,
      showBismillah: showBismillah ?? this.showBismillah,
      bismillahColor: bismillahColor ?? this.bismillahColor,
      bismillahSize: bismillahSize ?? this.bismillahSize,
      bismillahY: bismillahY ?? this.bismillahY,
      showTranslation: showTranslation ?? this.showTranslation,
      translationColor: translationColor ?? this.translationColor,
      translationHighlightColor:
          translationHighlightColor ?? this.translationHighlightColor,
      translationHighlightMode:
          translationHighlightMode ?? this.translationHighlightMode,
      translationFontSize:
          translationFontSize ?? this.translationFontSize,
      translationY: translationY ?? this.translationY,
      backgroundKind: backgroundKind ?? this.backgroundKind,
      backgroundStart: backgroundStart ?? this.backgroundStart,
      backgroundEnd: backgroundEnd ?? this.backgroundEnd,
      backgroundImage: clearBackgroundImage
          ? null
          : (backgroundImage ?? this.backgroundImage),
      backgroundImageOpacity:
          backgroundImageOpacity ?? this.backgroundImageOpacity,
      backgroundImageX: backgroundImageX ?? this.backgroundImageX,
      backgroundImageY: backgroundImageY ?? this.backgroundImageY,
      frameStyle: frameStyle ?? this.frameStyle,
      frameColor: frameColor ?? this.frameColor,
      playerStyle: playerStyle ?? this.playerStyle,
      playerShowAyah: playerShowAyah ?? this.playerShowAyah,
      playerShowTranslation:
          playerShowTranslation ?? this.playerShowTranslation,
      playerShowQuran: playerShowQuran ?? this.playerShowQuran,
      playerTranslationInside:
          playerTranslationInside ?? this.playerTranslationInside,
      playerShowRemaining:
          playerShowRemaining ?? this.playerShowRemaining,
      playerY: playerY ?? this.playerY,
      playerShowBrand: playerShowBrand ?? this.playerShowBrand,
      playerBrand: playerBrand ?? this.playerBrand,
      playerAlign: playerAlign ?? this.playerAlign,
      playerPadding: playerPadding ?? this.playerPadding,
      playerHeight: playerHeight ?? this.playerHeight,
      translationStyle: translationStyle ?? this.translationStyle,
      textGlow: textGlow ?? this.textGlow,
    );
  }
}
