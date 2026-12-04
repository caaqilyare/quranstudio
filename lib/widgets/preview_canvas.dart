import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models.dart';
import '../static_data.dart';
import '../surah_data.dart';

/// The live video canvas. Everything is laid out in "design pixels" (1080 wide
/// for 9:16 / 1:1, 1920 wide for 16:9) and scaled to the available preview size,
/// so the on-screen preview matches the exported MP4.
class PreviewCanvas extends StatelessWidget {
  final StudioConfig config;
  final StudioData data;
  final int timeMs;
  final Uint8List? backgroundImageBytes;

  const PreviewCanvas({
    super.key,
    required this.config,
    required this.data,
    required this.timeMs,
    this.backgroundImageBytes,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final scale = width / config.aspect.designWidth;
        final activeIndex = data.verses.isEmpty
            ? 0
            : data.activeVerseIndex(timeMs);
        final activeVerse = data.verses.isEmpty
            ? null
            : data.verses[activeIndex.clamp(0, data.verses.length - 1)];
        final activeWord =
            activeVerse?.timing?.activeWordProgressAt(timeMs)?.position;
        final isPlayer = config.frameStyle == FrameStyle.player;

        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              _background(width, height),
              if (!isPlayer && config.showSurahHeader)
                Positioned(
                  top: height * config.surahHeaderY / 100,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text(
                      's${config.surahId.toString().padLeft(3, '0')}',
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontFamily: 'SurahNames',
                        fontSize: width * config.surahHeaderSize / 100,
                        color: config.surahHeaderColor,
                        height: 1,
                        letterSpacing: 0,
                        shadows: [
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.35),
                            blurRadius: 12 * scale,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (!isPlayer && config.showBismillah && config.surahId != 9)
                Positioned(
                  top: height * config.bismillahY / 100,
                  left: width * (1 - config.bismillahSize / 100) / 2,
                  width: width * config.bismillahSize / 100,
                  child: SvgPicture.asset(
                    'assets/svg/bismillah.svg',
                    colorFilter: ColorFilter.mode(
                      config.bismillahColor,
                      BlendMode.srcIn,
                    ),
                    fit: BoxFit.contain,
                  ),
                ),
              if (isPlayer &&
                  config.playerShowQuran &&
                  !config.playerShowAyah &&
                  activeVerse != null)
                _quranText(
                  width: width,
                  height: height,
                  scale: scale,
                  verse: activeVerse,
                  verseIndex: activeIndex,
                  activeWord: activeWord,
                ),
              if (isPlayer)
                _playerCard(
                  width: width,
                  height: height,
                  scale: scale,
                  verse: activeVerse,
                  activeWord: activeWord,
                ),
              if (!isPlayer && activeVerse != null)
                _quranText(
                  width: width,
                  height: height,
                  scale: scale,
                  verse: activeVerse,
                  verseIndex: activeIndex,
                  activeWord: activeWord,
                ),
              if (!isPlayer && config.showTranslation && activeVerse != null)
                _translation(
                  width: width,
                  height: height,
                  scale: scale,
                  verse: activeVerse,
                  timeMs: timeMs,
                ),
              if (config.frameStyle != FrameStyle.none && !isPlayer)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _FramePainter(
                        config.frameStyle,
                        config.frameColor,
                        scale,
                      ),
                    ),
                  ),
                ),
              if (data.verses.isEmpty)
                Container(
                  color: Colors.black.withValues(alpha: 0.25),
                  alignment: Alignment.center,
                  child: const Text(
                    'Loading the ayahs…',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      color: Colors.white70,
                      fontFamily: 'Lato',
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _background(double width, double height) {
    final image = config.backgroundImage;
    final hasBytes = backgroundImageBytes != null;
    final hasUrl = image != null && image.startsWith('http');
    if (config.backgroundKind == BackgroundKind.image && (hasBytes || hasUrl)) {
      final alignment = Alignment(
        (config.backgroundImageX / 50) - 1,
        (config.backgroundImageY / 50) - 1,
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          if (hasBytes)
            Image.memory(
              backgroundImageBytes!,
              fit: BoxFit.cover,
              alignment: alignment,
              gaplessPlayback: true,
            )
          else
            Image.network(
              image!,
              fit: BoxFit.cover,
              alignment: alignment,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) => _gradientBackground(),
            ),
          Container(
            color: Colors.black.withValues(
              alpha: config.backgroundImageOpacity.clamp(0.0, 1.0),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 1.15,
                colors: [Color(0x00000000), Color(0x55000000)],
                stops: [0.55, 1.0],
              ),
            ),
          ),
        ],
      );
    }
    if (config.backgroundKind == BackgroundKind.solid) {
      return ColoredBox(color: config.backgroundStart);
    }
    return _gradientBackground();
  }

  Widget _gradientBackground() {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [config.backgroundStart, config.backgroundEnd],
        ),
      ),
    );
  }

  Widget _quranText({
    required double width,
    required double height,
    required double scale,
    required Verse verse,
    required int verseIndex,
    required int? activeWord,
  }) {
    final size = config.quranFontSize * scale;
    final style = TextStyle(
      fontFamily: config.script == ScriptMode.indopak ? 'IndoPak' : 'AmiriQuran',
      fontSize: size,
      height: config.script == ScriptMode.indopak ? 1.9 : 1.75,
      color: config.textColor,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
    );

    if (config.vizMode == VizMode.stream) {
      return _StreamVerse(
        config: config,
        data: data,
        timeMs: timeMs,
        width: width,
        height: height,
        scale: scale,
        activeVerseIndex: verseIndex,
        activeWord: activeWord,
      );
    }

    final words = verse.words;
    final spacing = (config.wordSpacing + 8) * scale;
    final smooth = config.smoothHighlight && config.enableHighlight;
    final spread = config.highlightSpread.clamp(0.4, 6.0);
    final wordProgress = smooth
        ? verse.timing?.activeWordProgressAt(timeMs)
        : null;
    final progress = _marqueeEase(wordProgress?.progress ?? 0.0);

    double strengthAt(int index, int? activeIndex) {
      if (!config.enableHighlight || activeIndex == null) return 0;
      if (!smooth) return index == activeIndex ? 1.0 : 0.0;
      final focus = activeIndex + progress;
      return _smoothStrength((index - focus).abs(), spread);
    }

    if (config.vizMode == VizMode.single) {
      final chunks = _chunkWords(words, 4);
      var chunkIndex = 0;
      if (activeWord != null) {
        final found = chunks.indexWhere(
          (c) => c.any((w) => w.position == activeWord),
        );
        if (found >= 0) chunkIndex = found;
      }
      final chunk = chunks.isEmpty ? words : chunks[chunkIndex];
      final activeInChunk =
          chunk.indexWhere((w) => w.position == activeWord);
      return Positioned(
        top: height * config.quranTextY / 100 - size * 0.85,
        left: width * 0.05,
        right: width * 0.05,
        child: Wrap(
          alignment: WrapAlignment.center,
          runAlignment: WrapAlignment.center,
          textDirection: TextDirection.rtl,
          spacing: spacing,
          runSpacing: size * 0.28,
          children: [
            for (var i = 0; i < chunk.length; i++)
              _wordWidget(
                word: chunk[i],
                verse: verse,
                style: style,
                size: size,
                strength: strengthAt(
                  i,
                  activeInChunk >= 0 ? activeInChunk : null,
                ),
                scaleWords: false,
              ),
          ],
        ),
      );
    }

    final activeIndex = words.indexWhere((w) => w.position == activeWord);
    return Positioned(
      top: height * config.quranTextY / 100 - size * 1.5,
      left: width * 0.08,
      right: width * 0.08,
      child: Wrap(
        alignment: WrapAlignment.center,
        runAlignment: WrapAlignment.center,
        textDirection: TextDirection.rtl,
        spacing: spacing,
        runSpacing: size * 0.24,
        children: [
          for (var i = 0; i < words.length; i++)
            _wordWidget(
              word: words[i],
              verse: verse,
              style: style,
              size: size,
              strength: strengthAt(
                i,
                activeIndex >= 0 ? activeIndex : null,
              ),
              scaleWords: false,
            ),
        ],
      ),
    );
  }

  Widget _wordWidget({
    required QuranWord word,
    required Verse verse,
    required TextStyle style,
    required double size,
    required double strength,
    required bool scaleWords,
  }) {
    final s = strength.clamp(0.0, 1.0);
    if (word.isEnd) {
      final badgeColor = Color.lerp(
        config.verseNumberColor,
        config.highlightColor,
        s,
      )!;
      return Padding(
        padding: EdgeInsets.only(top: size * 0.1),
        child: _AyahBadge(
          number: verse.number,
          size: size * 0.9,
          color: badgeColor,
        ),
      );
    }
    final glow = config.textGlow.clamp(0.0, 1.0);
    final color = Color.lerp(config.textColor, config.highlightColor, s)!;
    final text = Text(
      word.display(config.script),
      textScaler: TextScaler.noScaling,
      style: style.copyWith(
        color: color,
        shadows: [
          Shadow(
            color: Color.lerp(
              config.textColor.withValues(alpha: 0.1),
              config.highlightColor.withValues(alpha: 0.95),
              s,
            )!,
            blurRadius: size * (0.08 + (0.25 + 0.75 * s) * glow),
          ),
          Shadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: size * 0.12,
            offset: Offset(0, size * 0.04),
          ),
        ],
      ),
    );
    if (!scaleWords) return text;
    return Transform.scale(scale: 1 + 0.15 * s, child: text);
  }

  /// A translation that follows the recitation with a soft horizontal wipe.
  /// Used by the player card so its translation moves with the Quran too.
  Widget _followTranslation({
    required String text,
    required Verse verse,
    required TextStyle style,
    required TextAlign align,
    required Color baseColor,
    required Color highlightColor,
    required int maxLines,
    required double glowRadius,
  }) {
    final base = Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: align,
      textScaler: TextScaler.noScaling,
      style: style.copyWith(color: baseColor),
    );
    final mode = config.translationHighlightMode;
    if (mode == TranslationHighlight.none || text.isEmpty) return base;

    final timing = verse.timing;
    var progress = 1.0;
    if (timing != null && timing.endMs > timing.startMs) {
      progress = ((timeMs - timing.startMs) /
              (timing.endMs - timing.startMs))
          .clamp(0.0, 1.0);
    }
    var fraction = progress;
    if (mode == TranslationHighlight.word && text.isNotEmpty) {
      final cut = (text.length * progress).round().clamp(0, text.length);
      var end = cut;
      while (end < text.length && text[end] != ' ') {
        end++;
      }
      fraction = end / text.length;
    }
    const softness = 0.07;
    final left = (fraction - softness).clamp(0.0, 1.0);
    final right = (fraction + softness).clamp(0.0, 1.0);
    final hi = Text(
      text,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: align,
      textScaler: TextScaler.noScaling,
      style: style.copyWith(
        color: highlightColor,
        shadows: [
          Shadow(
            color: highlightColor.withValues(alpha: 0.75),
            blurRadius: glowRadius,
          ),
        ],
      ),
    );
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        base,
        ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: const [
              Colors.white,
              Colors.white,
              Colors.transparent,
              Colors.transparent,
            ],
            stops: [0, left, right, 1],
          ).createShader(rect),
          child: hi,
        ),
      ],
    );
  }

  Widget _translation({
    required double width,
    required double height,
    required double scale,
    required Verse verse,
    required int timeMs,
  }) {
    final size = config.translationFontSize * scale;
    final isPage = config.vizMode == VizMode.page;
    final ts = config.translationStyle;
    final baseStyle = TextStyle(
      fontFamily: 'Lato',
      fontSize: size,
      fontWeight: isPage ? FontWeight.w700 : ts.weight,
      fontStyle: isPage ? FontStyle.italic : ts.style,
      color: config.translationColor,
      height: ts.height,
      letterSpacing: isPage ? 0.4 : ts.letterSpacing,
      shadows: [
        Shadow(
          color: Colors.black.withValues(alpha: 0.7),
          blurRadius: size * 0.35,
          offset: Offset(0, size * 0.06),
        ),
      ],
    );

    final mode = config.translationHighlightMode;
    final highlight = mode != TranslationHighlight.none;
    final text = isPage ? verse.translation.toUpperCase() : verse.translation;
    final baseColor = highlight
        ? config.translationColor.withValues(alpha: 0.38)
        : config.translationColor;

    final baseText = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text, style: TextStyle(color: baseColor)),
        ],
      ),
      textAlign: TextAlign.center,
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
      style: baseStyle,
    );

    Widget textWidget;
    if (!highlight || text.isEmpty) {
      textWidget = baseText;
    } else {
      final timing = verse.timing;
      var progress = 1.0;
      if (timing != null && timing.endMs > timing.startMs) {
        progress = ((timeMs - timing.startMs) /
                (timing.endMs - timing.startMs))
            .clamp(0.0, 1.0);
      }
      var fraction = progress;
      if (mode == TranslationHighlight.word && text.isNotEmpty) {
        final cut = (text.length * progress).round().clamp(0, text.length);
        var end = cut;
        while (end < text.length && text[end] != ' ') {
          end++;
        }
        fraction = end / text.length;
      }
      const softness = 0.05;
      final left = (fraction - softness).clamp(0.0, 1.0);
      final right = (fraction + softness).clamp(0.0, 1.0);
      final highlightText = Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: text,
              style: TextStyle(
                color: config.translationHighlightColor,
                shadows: [
                  Shadow(
                    color: config.translationHighlightColor.withValues(
                      alpha: 0.75,
                    ),
                    blurRadius: size * 0.5,
                  ),
                ],
              ),
            ),
          ],
        ),
        textAlign: TextAlign.center,
        textScaler: TextScaler.noScaling,
        textDirection: TextDirection.ltr,
        style: baseStyle,
      );
      textWidget = Stack(
        alignment: Alignment.topCenter,
        children: [
          baseText,
          ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: const [
                Colors.white,
                Colors.white,
                Colors.transparent,
                Colors.transparent,
              ],
              stops: [0, left, right, 1],
            ).createShader(rect),
            child: highlightText,
          ),
        ],
      );
    }

    final styled = ts.capsule
        ? Container(
            padding: EdgeInsets.symmetric(
              horizontal: 22 * scale,
              vertical: 12 * scale,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(24 * scale),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.14),
                width: 1 * scale,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  blurRadius: 18 * scale,
                ),
              ],
            ),
            child: textWidget,
          )
        : textWidget;

    return Positioned(
      top: height * config.translationY / 100 - size * 0.8,
      left: width * 0.07,
      right: width * 0.07,
      child: styled,
    );
  }

  Widget _playerCard({
    required double width,
    required double height,
    required double scale,
    required Verse? verse,
    required int? activeWord,
  }) {
    final palette = _PlayerPalette.of(config.playerStyle, config.frameColor);
    final cardWidth = width * 0.88;
    final h = config.playerHeight.clamp(0.7, 1.4);
    final v = scale * h;
    final padding = config.playerPadding * scale;
    final vPadding = config.playerPadding * v;
    final radius = 30.0 * scale;
    final duration = data.durationMs;
    final elapsed = (timeMs - data.startMs).clamp(0, duration);
    final progress = duration <= 0 ? 0.0 : elapsed / duration;
    final surah = surahs.firstWhere(
      (s) => s.number == config.surahId,
      orElse: () => surahs.first,
    );
    final reciter = config.audioSource == AudioSource.custom
        ? 'Custom recitation'
        : reciters
            .firstWhere(
              (r) => r.id == config.reciterId,
              orElse: () => reciters.first,
            )
            .name;
    final translation = translationById(config.translationId);
    final translationLabel = translation.providerLabel == 'QuranEnc'
        ? 'Translation · ${translation.name} · QuranEnc'
        : 'Translation · ${translation.name}';
    final remaining = (duration - elapsed).clamp(0, duration);
    final showTranslationInside =
        config.playerShowTranslation && config.playerTranslationInside;
    final showTranslationBelow =
        config.playerShowTranslation && !config.playerTranslationInside;

    final card = Container(
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: vPadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette.background,
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: palette.border, width: 1.2 * scale),
        boxShadow: [
          BoxShadow(
            color: palette.glow.withValues(alpha: 0.35),
            blurRadius: 32 * scale,
            spreadRadius: 2 * scale,
            offset: Offset(0, 12 * scale),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 24 * scale,
            offset: Offset(0, 10 * scale),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (config.playerStyle == PlayerStyle.apple ||
              config.playerStyle == PlayerStyle.youtube) ...[
            Center(
              child: _PlayerArt(
                palette: palette,
                style: config.playerStyle,
                size: (config.playerStyle == PlayerStyle.apple ? 82 : 72) * v,
                radius: (config.playerStyle == PlayerStyle.apple ? 24 : 20) *
                    v,
              ),
            ),
            SizedBox(height: 12 * v),
            Center(
              child: Text(
                surah.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 17 * scale,
                  fontWeight: FontWeight.w800,
                  color: palette.text,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            SizedBox(height: 3 * v),
            Center(
              child: Text(
                '${surah.arabic} · $reciter',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 10 * scale,
                  color: palette.muted,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ] else
            Row(
              children: [
                _PlayerArt(
                  palette: palette,
                  style: config.playerStyle,
                  size: 52 * v,
                  radius:
                      (config.playerStyle == PlayerStyle.apple ? 22 : 16) * v,
                ),
                SizedBox(width: 12 * scale),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        surah.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 16 * scale,
                          fontWeight: FontWeight.w800,
                          color: palette.text,
                          letterSpacing: 0.2,
                        ),
                      ),
                      SizedBox(height: 2 * v),
                      Text(
                        '${surah.arabic} · $reciter',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 10 * scale,
                          color: palette.muted,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.graphic_eq_rounded,
                  color: palette.accent,
                  size: 24 * v,
                ),
              ],
            ),
          if (config.playerStyle == PlayerStyle.soundcloud) ...[
            SizedBox(height: 10 * v),
            _waveform(palette, v, progress),
          ],
          if (config.playerShowAyah || showTranslationInside)
            SizedBox(height: 16 * v),
          if (config.playerShowAyah && verse != null)
            _playerAyah(
              verse: verse,
              activeWord: activeWord,
              scale: scale,
              palette: palette,
            ),
          if (config.playerShowAyah && showTranslationInside && verse != null)
            SizedBox(height: 12 * v),
          if (showTranslationInside && verse != null)
            _followTranslation(
              text: verse.translation,
              verse: verse,
              maxLines: 3,
              align: config.playerAlign.textAlign,
              baseColor: palette.muted,
              highlightColor: palette.accent2,
              glowRadius: 10 * scale,
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: config.translationFontSize * scale * 0.82,
                fontWeight: config.translationStyle.weight,
                fontStyle: config.translationStyle.style,
                height: config.translationStyle.height,
                letterSpacing: config.translationStyle.letterSpacing,
              ),
            ),
          SizedBox(height: 18 * v),
          _playerProgress(progress, palette, v),
          SizedBox(height: 7 * v),
          Row(
            children: [
              Text(
                _formatTime(elapsed),
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 9 * scale,
                  fontWeight: FontWeight.w700,
                  color: palette.muted,
                ),
              ),
              const Spacer(),
              Text(
                config.playerShowRemaining
                    ? '-${_formatTime(remaining)}'
                    : _formatTime(duration),
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 9 * scale,
                  fontWeight: FontWeight.w700,
                  color: config.playerShowRemaining
                      ? palette.accent2
                      : palette.muted,
                ),
              ),
            ],
          ),
          SizedBox(height: 10 * v),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Icon(
                Icons.shuffle_rounded,
                color: palette.muted,
                size: 18 * v,
              ),
              Icon(
                Icons.skip_previous_rounded,
                color: palette.text,
                size: 26 * v,
              ),
              Container(
                width: 46 * v,
                height: 46 * v,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [palette.accent, palette.accent2],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: palette.accent.withValues(alpha: 0.45),
                      blurRadius: 16 * v,
                      offset: Offset(0, 6 * v),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.pause_rounded,
                  color: palette.onAccent,
                  size: 24 * v,
                ),
              ),
              Icon(
                Icons.skip_next_rounded,
                color: palette.text,
                size: 26 * v,
              ),
              Icon(
                Icons.repeat_rounded,
                color: palette.muted,
                size: 18 * v,
              ),
            ],
          ),
          if (config.playerShowBrand) ...[
            SizedBox(height: 10 * v),
            Container(
              height: 1 * v,
              color: palette.border.withValues(alpha: 0.3),
            ),
            SizedBox(height: 8 * v),
            Center(
              child: ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => LinearGradient(
                  colors: [palette.accent, palette.accent2],
                ).createShader(bounds),
                child: Text(
                  config.playerBrand.trim().isEmpty
                      ? 'Ahluquran'
                      : config.playerBrand,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 11 * scale,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 3.2 * scale,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    return Positioned(
      left: (width - cardWidth) / 2,
      bottom: height * config.playerY / 100,
      width: cardWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          card,
          if (showTranslationBelow && verse != null) ...[
            SizedBox(height: 14 * v),
            _followTranslation(
              text: verse.translation,
              verse: verse,
              maxLines: 3,
              align: config.playerAlign.textAlign,
              baseColor: config.translationColor,
              highlightColor: config.translationHighlightColor,
              glowRadius: 14 * scale,
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: config.translationFontSize * scale * 0.9,
                fontWeight: config.translationStyle.weight,
                fontStyle: config.translationStyle.style,
                height: config.translationStyle.height,
                letterSpacing: config.translationStyle.letterSpacing,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.75),
                    blurRadius: 12 * scale,
                    offset: Offset(0, 3 * scale),
                  ),
                ],
              ),
            ),
          ],
          if (config.playerShowTranslation) ...[
            SizedBox(height: 8 * v),
            Center(
              child: Text(
                translationLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 9 * scale,
                  fontWeight: FontWeight.w700,
                  color: config.translationColor.withValues(alpha: 0.72),
                  letterSpacing: 0.6,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.6),
                      blurRadius: 8 * scale,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _waveform(_PlayerPalette palette, double v, double progress) {
    const bars = 32;
    final height = 24.0 * v;
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slot = constraints.maxWidth / bars;
          final maxBarWidth = math.max(1.0, 6.0 * v);
          final barWidth = (slot * 0.55).clamp(1.0, maxBarWidth);
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(bars, (i) {
              final seed = (i * 37) % 11;
              final factor = 0.35 + 0.065 * seed;
              final played = (i / bars) <= progress;
              final barHeight =
                  (height * factor).clamp(3 * v, height);
              return Container(
                width: barWidth,
                height: barHeight,
                decoration: BoxDecoration(
                  color: played
                      ? palette.accent
                      : palette.muted.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(barWidth),
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _playerAyah({
    required Verse verse,
    required int? activeWord,
    required double scale,
    required _PlayerPalette palette,
  }) {
    final base = TextStyle(
      fontFamily: config.script == ScriptMode.indopak ? 'IndoPak' : 'AmiriQuran',
      fontSize: config.quranFontSize * scale * 0.62,
      height: config.script == ScriptMode.indopak ? 1.9 : 1.7,
      color: palette.text,
      letterSpacing: 0,
      leadingDistribution: TextLeadingDistribution.even,
      shadows: [
        Shadow(
          color: Colors.black.withValues(alpha: 0.45),
          blurRadius: 8 * scale,
          offset: Offset(0, 3 * scale),
        ),
      ],
    );
    final spans = <InlineSpan>[];
    final smooth = config.smoothHighlight && config.enableHighlight;
    final spread = config.highlightSpread.clamp(0.4, 6.0);
    final progress = smooth
        ? _marqueeEase(
            verse.timing?.activeWordProgressAt(timeMs)?.progress ?? 0.0,
          )
        : 0.0;
    final activeIndex = verse.words.indexWhere(
      (w) => !w.isEnd && w.position == activeWord,
    );
    for (var i = 0; i < verse.words.length; i++) {
      final word = verse.words[i];
      if (word.isEnd) {
        spans.add(
          TextSpan(
            text: '  ﴿${_arabicNumber(verse.number)}﴾',
            style: base.copyWith(
              color: palette.accent,
              fontSize: base.fontSize! * 0.72,
            ),
          ),
        );
        continue;
      }
      final strength = !config.enableHighlight
          ? 0.0
          : smooth
              ? _smoothStrength(
                  (i - (activeIndex + progress)).abs(),
                  spread,
                )
              : (word.position == activeWord ? 1.0 : 0.0);
      spans.add(
        TextSpan(
          text: '${word.display(config.script)} ',
          style: base.copyWith(
            color: Color.lerp(
              palette.text,
              config.highlightColor,
              strength,
            ),
            shadows: [
              Shadow(
                color: Color.lerp(
                  Colors.transparent,
                  config.highlightColor.withValues(alpha: 0.9),
                  strength,
                )!,
                blurRadius: 14 * scale * strength,
              ),
            ],
          ),
        ),
      );
    }
    return Text.rich(
      TextSpan(children: spans),
      textAlign: config.playerAlign.textAlign,
      textDirection: TextDirection.rtl,
      textScaler: TextScaler.noScaling,
      maxLines: 4,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _playerProgress(
    double progress,
    _PlayerPalette palette,
    double scale,
  ) {
    final barHeight = 5 * scale;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final filled = width * progress.clamp(0.0, 1.0);
        return SizedBox(
          height: barHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: palette.border.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(barHeight),
                ),
              ),
              Container(
                width: filled,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [palette.accent, palette.accent2],
                  ),
                  borderRadius: BorderRadius.circular(barHeight),
                  boxShadow: [
                    BoxShadow(
                      color: palette.accent.withValues(alpha: 0.5),
                      blurRadius: 8 * scale,
                    ),
                  ],
                ),
              ),
              Positioned(
                left: (filled - barHeight * 1.3)
                    .clamp(0.0, width - barHeight * 2.6),
                top: -barHeight * 0.8,
                child: Container(
                  width: barHeight * 2.6,
                  height: barHeight * 2.6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.accent2,
                    boxShadow: [
                      BoxShadow(
                        color: palette.accent2.withValues(alpha: 0.7),
                        blurRadius: 10 * scale,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StreamVerse extends StatelessWidget {
  final StudioConfig config;
  final StudioData data;
  final int timeMs;
  final double width;
  final double height;
  final double scale;
  final int activeVerseIndex;
  final int? activeWord;

  const _StreamVerse({
    required this.config,
    required this.data,
    required this.timeMs,
    required this.width,
    required this.height,
    required this.scale,
    required this.activeVerseIndex,
    required this.activeWord,
  });

  static final Map<String, _StreamLayout> _cache = {};

  @override
  Widget build(BuildContext context) {
    final signature =
        '${config.surahId}-${config.verseStart}-${config.verseEnd}-${config.script.name}-${config.quranFontSize}-${config.wordSpacing}-${data.verses.length}';
    final layout = _cache.putIfAbsent(
      signature,
      () => _measure(config, data),
    );
    final size = config.quranFontSize * scale;
    final centerY = height * config.quranTextY / 100;
    final designWidth = config.aspect.designWidth;

    var activeItemIndex = 0;
    if (activeWord != null) {
      final found = layout.items.indexWhere(
        (item) =>
            item.verseIndex == activeVerseIndex &&
            item.word != null &&
            item.word!.position == activeWord,
      );
      if (found >= 0) activeItemIndex = found;
    }
    final items = layout.items;
    final activeItem = items.isEmpty
        ? null
        : items[activeItemIndex.clamp(0, items.length - 1)];
    final smooth = config.smoothHighlight && config.enableHighlight;
    final activeTiming =
        activeVerseIndex >= 0 && activeVerseIndex < data.verses.length
            ? data.verses[activeVerseIndex].timing
            : null;
    final progress = smooth
        ? _marqueeEase(
            activeTiming?.activeWordProgressAt(timeMs)?.progress ?? 0.0,
          )
        : 0.0;
    final spread = config.highlightSpread.clamp(0.4, 6.0);
    var focusCenter = activeItem == null
        ? 0.0
        : activeItem.left + activeItem.width / 2;
    if (smooth && items.isNotEmpty && activeItem != null) {
      final nextIndex = (activeItemIndex + 1).clamp(0, items.length - 1);
      final nextItem = items[nextIndex];
      focusCenter +=
          (nextItem.left + nextItem.width / 2 - focusCenter) * progress;
    }
    final offset = designWidth / 2 - focusCenter;

    final glow = config.textGlow.clamp(0.0, 1.0);
    final children = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final x = (item.left + offset) * scale;
      if (x < -width * 0.35 || x > width * 1.35) continue;
      final center = x + item.width * scale / 2;
      final dist = (center - width / 2).abs();
      final fadeStart = size * 1.6;
      final threshold = width * 0.48;
      var opacity = 1.0;
      if (dist > fadeStart && threshold > fadeStart) {
        opacity = 1 - (dist - fadeStart) / (threshold - fadeStart);
      }
      opacity = opacity.clamp(0.0, 1.0);
      if (opacity <= 0.01) continue;

      final strength = !config.enableHighlight
          ? 0.0
          : smooth
              ? _smoothStrength(
                  (i - (activeItemIndex + progress)).abs(),
                  spread,
                )
              : (i == activeItemIndex ? 1.0 : 0.0);
      Widget child;
      if (item.isEnd) {
        child = _AyahBadge(
          number: item.verseNumber,
          size: size * 0.9,
          color: Color.lerp(
            config.verseNumberColor,
            config.highlightColor,
            strength,
          )!,
        );
      } else {
        child = Text(
          item.text,
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontFamily:
                config.script == ScriptMode.indopak ? 'IndoPak' : 'AmiriQuran',
            fontSize: size,
            height: config.script == ScriptMode.indopak ? 1.9 : 1.75,
            color: Color.lerp(
              config.textColor,
              config.highlightColor,
              strength,
            )!,
            letterSpacing: 0,
            shadows: [
              Shadow(
                color: Color.lerp(
                  config.textColor.withValues(alpha: 0.1),
                  config.highlightColor.withValues(alpha: 0.95),
                  strength,
                )!,
                blurRadius:
                    size * (0.08 + (0.25 + 0.75 * strength) * glow),
              ),
              Shadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: size * 0.12,
                offset: Offset(0, size * 0.04),
              ),
            ],
          ),
        );
        if (strength > 0.001) {
          child = Transform.scale(
            scale: 1 + 0.15 * strength,
            child: child,
          );
        }
      }

      children.add(
        Positioned(
          left: x,
          top: centerY - size * 0.82,
          child: Opacity(opacity: opacity, child: child),
        ),
      );
    }

    return Positioned.fill(
      child: ClipRect(
        child: ShaderMask(
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.transparent,
              Colors.white,
              Colors.white,
              Colors.transparent,
            ],
            stops: [0, 0.12, 0.88, 1],
          ).createShader(rect),
          blendMode: BlendMode.dstIn,
          child: Stack(children: children),
        ),
      ),
    );
  }

  static _StreamLayout _measure(StudioConfig config, StudioData data) {
    final style = TextStyle(
      fontFamily:
          config.script == ScriptMode.indopak ? 'IndoPak' : 'AmiriQuran',
      fontSize: config.quranFontSize,
      height: config.script == ScriptMode.indopak ? 1.9 : 1.75,
    );
    final gap = config.quranFontSize * 0.5 + config.wordSpacing;
    final items = <_StreamItem>[];
    for (var v = 0; v < data.verses.length; v++) {
      final verse = data.verses[v];
      for (final word in verse.words) {
        double w;
        if (word.isEnd) {
          w = config.quranFontSize * 0.9;
        } else {
          final painter = TextPainter(
            text: TextSpan(text: word.display(config.script), style: style),
            textDirection: TextDirection.rtl,
            textScaler: TextScaler.noScaling,
            maxLines: 1,
          )..layout();
          w = painter.width;
        }
        items.add(
          _StreamItem(
            word: word,
            verseIndex: v,
            verseNumber: verse.number,
            width: w,
          ),
        );
      }
    }
    var cursor = 0.0;
    for (final item in items) {
      item.left = cursor;
      cursor += item.width + gap;
    }
    final total = cursor - (items.isEmpty ? 0 : gap);
    // Center the whole line around zero before the camera offset is applied.
    for (final item in items) {
      item.left -= total / 2;
    }
    return _StreamLayout(items);
  }
}

class _StreamLayout {
  final List<_StreamItem> items;
  _StreamLayout(this.items);
}

class _StreamItem {
  final QuranWord? word;
  final int verseIndex;
  final int verseNumber;
  final double width;
  double left = 0;

  _StreamItem({
    required this.word,
    required this.verseIndex,
    required this.verseNumber,
    required this.width,
  });

  bool get isEnd => word?.isEnd ?? false;
  String get text => word?.text ?? '';
}

class _AyahBadge extends StatelessWidget {
  final int number;
  final double size;
  final Color color;

  const _AyahBadge({
    required this.number,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _BadgePainter(color),
        child: Center(
          child: Text(
            _arabicNumber(number),
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: 'AmiriQuran',
              fontSize: size * 0.42,
              color: color,
              height: 1,
              letterSpacing: 0,
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgePainter extends CustomPainter {
  final Color color;
  _BadgePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * 0.46;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.035;
    canvas.drawCircle(center, radius, paint);
    final dot = Paint()..color = color;
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final p = center +
          Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      canvas.drawCircle(p, size.width * 0.035, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _BadgePainter oldDelegate) =>
      oldDelegate.color != color;
}

String _arabicNumber(int n) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((d) => digits[int.parse(d)]).join();
}

/// 0..1 falloff with soft edges, used by the marquee highlight.
double _smoothStrength(double distance, double spread) {
  if (spread <= 0.001) return distance < 0.5 ? 1 : 0;
  final t = (1 - distance / spread).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// Holds the glow on the current word for the first half, then glides to the
/// next word, so the highlight slides horizontally like a marquee.
double _marqueeEase(double progress) {
  final p = progress.clamp(0.0, 1.0);
  if (p <= 0.5) return 0;
  final t = (p - 0.5) / 0.5;
  return t * t * (3 - 2 * t);
}

List<List<QuranWord>> _chunkWords(List<QuranWord> words, int perChunk) {
  final chunks = <List<QuranWord>>[];
  var current = <QuranWord>[];
  for (var i = 0; i < words.length; i++) {
    final word = words[i];
    current.add(word);
    final next = i + 1 < words.length ? words[i + 1] : null;
    final nextIsEnd = next?.isEnd ?? false;
    if ((current.length >= perChunk && !nextIsEnd) ||
        word.isEnd ||
        i == words.length - 1) {
      chunks.add(current);
      current = <QuranWord>[];
    }
  }
  if (current.isNotEmpty) chunks.add(current);
  return chunks;
}

String _formatTime(int ms) {
  final total = (ms / 1000).round().clamp(0, 359999);
  final minutes = total ~/ 60;
  final seconds = total % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

class _PlayerPalette {
  final List<Color> background;
  final Color border;
  final Color accent;
  final Color accent2;
  final Color text;
  final Color muted;
  final Color onAccent;
  final Color glow;

  const _PlayerPalette({
    required this.background,
    required this.border,
    required this.accent,
    required this.accent2,
    required this.text,
    required this.muted,
    required this.onAccent,
    required this.glow,
  });

  static _PlayerPalette of(PlayerStyle style, Color frameColor) {
    switch (style) {
      case PlayerStyle.glass:
        return _PlayerPalette(
          background: const [Color(0xE6191A20), Color(0xCC0B0C10)],
          border: Colors.white.withValues(alpha: 0.22),
          accent: frameColor,
          accent2: const Color(0xFFF8FAFC),
          text: Colors.white,
          muted: const Color(0xFFCBD5E1),
          onAccent: const Color(0xFF111113),
          glow: frameColor,
        );
      case PlayerStyle.gold:
        return _PlayerPalette(
          background: const [Color(0xFF1C1509), Color(0xFF0B0906)],
          border: frameColor.withValues(alpha: 0.65),
          accent: frameColor,
          accent2: const Color(0xFFFFF1C2),
          text: const Color(0xFFFFF8E1),
          muted: const Color(0xFFCDBB8B),
          onAccent: const Color(0xFF1A1206),
          glow: frameColor,
        );
      case PlayerStyle.neon:
        return _PlayerPalette(
          background: const [Color(0xFF120A2A), Color(0xFF07030F)],
          border: const Color(0x99A855F7),
          accent: const Color(0xFFF472B6),
          accent2: const Color(0xFF22D3EE),
          text: Colors.white,
          muted: const Color(0xFFC4B5FD),
          onAccent: const Color(0xFF0B0618),
          glow: const Color(0xFF8B5CF6),
        );
      case PlayerStyle.minimal:
        return _PlayerPalette(
          background: const [Color(0xFF141416), Color(0xFF09090B)],
          border: Colors.white.withValues(alpha: 0.14),
          accent: const Color(0xFFF4F4F5),
          accent2: const Color(0xFFA1A1AA),
          text: const Color(0xFFF4F4F5),
          muted: const Color(0xFFA1A1AA),
          onAccent: const Color(0xFF09090B),
          glow: Colors.black,
        );
      case PlayerStyle.spotify:
        return _PlayerPalette(
          background: const [Color(0xFF1A1A1A), Color(0xFF0B0B0B)],
          border: const Color(0x1FFFFFFF),
          accent: const Color(0xFF1DB954),
          accent2: const Color(0xFF1ED760),
          text: Colors.white,
          muted: const Color(0xFFB3B3B3),
          onAccent: Colors.black,
          glow: const Color(0xFF1DB954),
        );
      case PlayerStyle.apple:
        return _PlayerPalette(
          background: const [Color(0xFF3A0B1C), Color(0xFF12040B)],
          border: const Color(0x66FA2D48),
          accent: const Color(0xFFFA2D48),
          accent2: const Color(0xFFFF7A8A),
          text: Colors.white,
          muted: const Color(0xFFE8C2CC),
          onAccent: Colors.white,
          glow: const Color(0xFFFA2D48),
        );
      case PlayerStyle.soundcloud:
        return _PlayerPalette(
          background: const [Color(0xFF2A1204), Color(0xFF140800)],
          border: const Color(0x66FF5500),
          accent: const Color(0xFFFF5500),
          accent2: const Color(0xFFFFB380),
          text: const Color(0xFFFFF4EC),
          muted: const Color(0xFFE8BFA6),
          onAccent: const Color(0xFF1A0A02),
          glow: const Color(0xFFFF5500),
        );
      case PlayerStyle.youtube:
        return _PlayerPalette(
          background: const [Color(0xFF1E0508), Color(0xFF0A0202)],
          border: const Color(0x55FF0033),
          accent: const Color(0xFFFF0033),
          accent2: const Color(0xFFFF6680),
          text: Colors.white,
          muted: const Color(0xFFD6B8BE),
          onAccent: Colors.white,
          glow: const Color(0xFFFF0033),
        );
    }
  }
}

class _PlayerArt extends StatelessWidget {
  final _PlayerPalette palette;
  final PlayerStyle style;
  final double size;
  final double radius;

  const _PlayerArt({
    required this.palette,
    required this.style,
    required this.size,
    required this.radius,
  });

  bool get _circular => style == PlayerStyle.youtube;

  IconData get _icon => switch (style) {
    PlayerStyle.spotify => Icons.album_rounded,
    PlayerStyle.apple => Icons.music_note_rounded,
    PlayerStyle.soundcloud => Icons.waves_rounded,
    PlayerStyle.youtube => Icons.play_arrow_rounded,
    _ => Icons.auto_stories_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: _circular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: _circular ? null : BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [palette.accent, palette.accent2],
        ),
        boxShadow: [
          BoxShadow(
            color: palette.accent.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        _icon,
        color: palette.onAccent,
        size: size * 0.5,
      ),
    );
  }
}

class _FramePainter extends CustomPainter {
  final FrameStyle style;
  final Color color;
  final double scale;

  _FramePainter(this.style, this.color, this.scale);

  @override
  void paint(Canvas canvas, Size size) {
    if (style == FrameStyle.none || style == FrameStyle.player) return;
    final inset = size.shortestSide * 0.035;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    final radius = size.shortestSide * 0.045;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));

    switch (style) {
      case FrameStyle.gold:
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2 * scale,
        );
        canvas.drawRRect(
          rrect.deflate(7 * scale),
          Paint()
            ..color = color.withValues(alpha: 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.9 * scale,
        );
        _diamondCorners(canvas, rect, color);
      case FrameStyle.neon:
        final shader = const LinearGradient(
          colors: [
            Color(0xFFF472B6),
            Color(0xFF8B5CF6),
            Color(0xFF22D3EE),
          ],
        ).createShader(rect);
        canvas.drawRRect(
          rrect,
          Paint()
            ..shader = shader
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7 * scale
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, 14 * scale),
        );
        canvas.drawRRect(
          rrect,
          Paint()
            ..shader = shader
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4 * scale,
        );
      case FrameStyle.glass:
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.34)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4 * scale,
        );
        canvas.drawRect(
          Rect.fromLTWH(
            rect.left + radius,
            rect.top,
            rect.width - radius * 2,
            1.3 * scale,
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.65),
        );
        for (final corner in [
          rect.topLeft,
          rect.topRight,
          rect.bottomLeft,
          rect.bottomRight,
        ]) {
          final offset = Offset(
            corner.dx == rect.left ? 14 * scale : -14 * scale,
            corner.dy == rect.top ? 14 * scale : -14 * scale,
          );
          canvas.drawCircle(
            corner + offset,
            2.1 * scale,
            Paint()..color = Colors.white.withValues(alpha: 0.7),
          );
        }
      case FrameStyle.ornate:
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = color.withValues(alpha: 0.8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2 * scale,
        );
        _ornateCorners(canvas, rect, color);
      case FrameStyle.cinema:
        final bar = size.height * 0.055;
        final black = Paint()..color = Colors.black.withValues(alpha: 0.94);
        canvas.drawRect(Rect.fromLTWH(0, 0, size.width, bar), black);
        canvas.drawRect(
          Rect.fromLTWH(0, size.height - bar, size.width, bar),
          black,
        );
        final line = Paint()
          ..color = color.withValues(alpha: 0.75)
          ..strokeWidth = 1.2 * scale;
        canvas.drawLine(Offset(0, bar), Offset(size.width, bar), line);
        canvas.drawLine(
          Offset(0, size.height - bar),
          Offset(size.width, size.height - bar),
          line,
        );
      case FrameStyle.none:
      case FrameStyle.player:
        break;
    }
  }

  void _diamondCorners(Canvas canvas, Rect rect, Color color) {
    final d = 6.5 * scale;
    final inset = 16 * scale;
    final points = [
      rect.topLeft + Offset(inset, inset),
      rect.topRight + Offset(-inset, inset),
      rect.bottomLeft + Offset(inset, -inset),
      rect.bottomRight + Offset(-inset, -inset),
    ];
    final paint = Paint()..color = color;
    for (final p in points) {
      final path = Path()
        ..moveTo(p.dx, p.dy - d)
        ..lineTo(p.dx + d, p.dy)
        ..lineTo(p.dx, p.dy + d)
        ..lineTo(p.dx - d, p.dy)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  void _ornateCorners(Canvas canvas, Rect rect, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4 * scale;
    final dot = Paint()..color = color;
    final off = 12 * scale;
    final len = 30 * scale;

    void corner(Offset origin, double sx, double sy) {
      final path = Path()
        ..moveTo(origin.dx + sx * off, origin.dy + sy * (off + len))
        ..lineTo(origin.dx + sx * off, origin.dy + sy * off)
        ..lineTo(origin.dx + sx * (off + len), origin.dy + sy * off);
      canvas.drawPath(path, paint);
      canvas.drawCircle(
        Offset(
          origin.dx + sx * (off + len * 0.62),
          origin.dy + sy * (off + len * 0.62),
        ),
        1.8 * scale,
        dot,
      );
    }

    corner(rect.topLeft, 1, 1);
    corner(rect.topRight, -1, 1);
    corner(rect.bottomLeft, 1, -1);
    corner(rect.bottomRight, -1, -1);
  }

  @override
  bool shouldRepaint(covariant _FramePainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.color != color ||
      oldDelegate.scale != scale;
}

