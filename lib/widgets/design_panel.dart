import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models.dart';
import '../static_data.dart';
import '../studio_controller.dart';
import 'studio_controls.dart';

class DesignPanel extends StatefulWidget {
  final StudioController controller;

  const DesignPanel({super.key, required this.controller});

  @override
  State<DesignPanel> createState() => _DesignPanelState();
}

class _DesignPanelState extends State<DesignPanel> {
  late final TextEditingController _imageUrl = TextEditingController(
    text: widget.controller.config.backgroundImage ?? '',
  );
  late final TextEditingController _brand = TextEditingController(
    text: widget.controller.config.playerBrand,
  );
  bool _picking = false;

  @override
  void dispose() {
    _imageUrl.dispose();
    _brand.dispose();
    super.dispose();
  }

  StudioController get controller => widget.controller;

  void _update(StudioConfig c) => controller.update(c);

  @override
  Widget build(BuildContext context) {
    final c = controller.config;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        const SectionLabel('Format'),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StudioSegmented<VizMode>(
                values: VizMode.values,
                selected: c.vizMode,
                label: (v) => v.label,
                onChanged: (v) => _update(c.copyWith(vizMode: v)),
              ),
              const SizedBox(height: 7),
              Text(
                c.vizMode.description,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 10,
                  color: StudioPalette.muted,
                ),
              ),
              const Divider(height: 22, color: StudioPalette.border),
              const Text(
                'ASPECT RATIO',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 9,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  color: StudioPalette.muted,
                ),
              ),
              const SizedBox(height: 8),
              StudioSegmented<AspectPreset>(
                values: AspectPreset.values,
                selected: c.aspect,
                label: (v) => v.label,
                onChanged: (v) => _update(c.copyWith(aspect: v)),
              ),
              const SizedBox(height: 7),
              Text(
                c.aspect.description,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 10,
                  color: StudioPalette.muted,
                ),
              ),
            ],
          ),
        ),
        const SectionLabel('Theme'),
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: themePresets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (ctx, i) {
              final preset = themePresets[i];
              final selected = preset.background.toARGB32() ==
                  c.backgroundStart.toARGB32();
              return GestureDetector(
                onTap: () => controller.applyTheme(preset),
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [preset.background, preset.backgroundAlt],
                        ),
                        border: Border.all(
                          color: selected
                              ? StudioPalette.gold
                              : StudioPalette.border,
                          width: selected ? 2 : 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      preset.name,
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? StudioPalette.gold
                            : StudioPalette.muted,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SectionLabel('Quran script'),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StudioSegmented<ScriptMode>(
                values: ScriptMode.values,
                selected: c.script,
                label: (v) => v.label,
                onChanged: controller.setScript,
              ),
              const SizedBox(height: 7),
              Text(
                c.script.description,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 10,
                  color: StudioPalette.muted,
                ),
              ),
              const Divider(height: 22, color: StudioPalette.border),
              StudioSlider(
                label: 'Quran text size',
                value: c.quranFontSize,
                min: 50,
                max: 125,
                display: (v) => '${v.round()} px',
                onChanged: (v) => _update(c.copyWith(quranFontSize: v)),
              ),
              StudioSlider(
                label: 'Vertical position',
                value: c.quranTextY,
                min: 25,
                max: 75,
                display: (v) => '${v.round()} %',
                onChanged: (v) => _update(c.copyWith(quranTextY: v)),
              ),
              StudioSlider(
                label: 'Word spacing',
                value: c.wordSpacing,
                min: 0,
                max: 20,
                display: (v) => '${v.round()} px',
                onChanged: (v) => _update(c.copyWith(wordSpacing: v)),
              ),
              StudioSlider(
                label: 'Text glow',
                value: c.textGlow,
                min: 0,
                max: 1,
                display: (v) => '${(v * 100).round()} %',
                onChanged: (v) => _update(c.copyWith(textGlow: v)),
              ),
            ],
          ),
        ),
        const SectionLabel('Quran style'),
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: quranStylePresets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (ctx, i) {
              final preset = quranStylePresets[i];
              final selected =
                  preset.text.toARGB32() == c.textColor.toARGB32() &&
                      preset.glow == c.textGlow;
              return GestureDetector(
                onTap: () => controller.applyQuranPreset(preset),
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: StudioPalette.panelAlt,
                        border: Border.all(
                          color: selected
                              ? StudioPalette.gold
                              : StudioPalette.border,
                          width: selected ? 2 : 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: preset.highlight.withValues(
                              alpha: 0.16 + 0.3 * preset.glow,
                            ),
                            blurRadius: 10 + 16 * preset.glow,
                          ),
                        ],
                      ),
                      child: Text(
                        'ع',
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontFamily: 'AmiriQuran',
                          fontSize: 24,
                          height: 1,
                          color: preset.text,
                          shadows: [
                            Shadow(
                              color: preset.highlight.withValues(
                                alpha: 0.5 + 0.4 * preset.glow,
                              ),
                              blurRadius: 6 + 14 * preset.glow,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      preset.name,
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? StudioPalette.gold
                            : StudioPalette.muted,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SectionLabel('Layout elements'),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StudioSwitch(
                label: 'Surah header',
                subtitle: 'Ornate surah name at the top',
                value: c.showSurahHeader,
                onChanged: (v) =>
                    _update(c.copyWith(showSurahHeader: v)),
              ),
              if (c.showSurahHeader) ...[
                StudioSlider(
                  label: 'Header size',
                  value: c.surahHeaderSize,
                  min: 8,
                  max: 32,
                  display: (v) => '${v.round()} %',
                  onChanged: (v) => _update(c.copyWith(surahHeaderSize: v)),
                ),
                StudioSlider(
                  label: 'Header position',
                  value: c.surahHeaderY,
                  min: 4,
                  max: 30,
                  display: (v) => '${v.round()} %',
                  onChanged: (v) => _update(c.copyWith(surahHeaderY: v)),
                ),
                ColorField(
                  label: 'Header colour',
                  color: c.surahHeaderColor,
                  onChanged: (v) => _update(c.copyWith(surahHeaderColor: v)),
                ),
              ],
              const Divider(height: 18, color: StudioPalette.border),
              StudioSwitch(
                label: 'Bismillah',
                subtitle: 'Hidden automatically for At-Tawbah',
                value: c.showBismillah,
                onChanged: (v) => _update(c.copyWith(showBismillah: v)),
              ),
              if (c.showBismillah) ...[
                StudioSlider(
                  label: 'Bismillah size',
                  value: c.bismillahSize,
                  min: 20,
                  max: 85,
                  display: (v) => '${v.round()} %',
                  onChanged: (v) => _update(c.copyWith(bismillahSize: v)),
                ),
                StudioSlider(
                  label: 'Bismillah position',
                  value: c.bismillahY,
                  min: 10,
                  max: 42,
                  display: (v) => '${v.round()} %',
                  onChanged: (v) => _update(c.copyWith(bismillahY: v)),
                ),
                ColorField(
                  label: 'Bismillah colour',
                  color: c.bismillahColor,
                  onChanged: (v) => _update(c.copyWith(bismillahColor: v)),
                ),
              ],
            ],
          ),
        ),
        const SectionLabel('Frame & player'),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: FrameStyle.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 9),
                  itemBuilder: (ctx, i) {
                    final style = FrameStyle.values[i];
                    return _FrameStyleTile(
                      style: style,
                      selected: c.frameStyle == style,
                      onTap: () => _update(c.copyWith(frameStyle: style)),
                    );
                  },
                ),
              ),
              const SizedBox(height: 9),
              Text(
                c.frameStyle.description,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 10,
                  color: StudioPalette.muted,
                ),
              ),
              if (c.frameStyle != FrameStyle.none &&
                  c.frameStyle != FrameStyle.player) ...[
                const Divider(height: 18, color: StudioPalette.border),
                ColorField(
                  label: 'Frame colour',
                  color: c.frameColor,
                  onChanged: (v) => _update(c.copyWith(frameColor: v)),
                ),
              ],
              if (c.frameStyle == FrameStyle.player) ...[
                const Divider(height: 18, color: StudioPalette.border),
                const Text(
                  'PLAYER STYLE',
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 9,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                    color: StudioPalette.muted,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 78,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: PlayerStyle.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 9),
                    itemBuilder: (ctx, i) {
                      final style = PlayerStyle.values[i];
                      return _PlayerStyleTile(
                        style: style,
                        selected: c.playerStyle == style,
                        onTap: () =>
                            _update(c.copyWith(playerStyle: style)),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  c.playerStyle.description,
                  style: const TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 10,
                    color: StudioPalette.muted,
                  ),
                ),
                const Divider(height: 18, color: StudioPalette.border),
                StudioSwitch(
                  label: 'Show the ayah',
                  subtitle: 'Arabic text inside the player card',
                  value: c.playerShowAyah,
                  onChanged: (v) => _update(c.copyWith(playerShowAyah: v)),
                ),
                StudioSwitch(
                  label: 'Show the translation',
                  subtitle: 'Your selected translation inside the card',
                  value: c.playerShowTranslation,
                  onChanged: (v) =>
                      _update(c.copyWith(playerShowTranslation: v)),
                ),
                if (c.playerShowTranslation) ...[
                  const SizedBox(height: 4),
                  const Text(
                    'TRANSLATION POSITION',
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 9,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w700,
                      color: StudioPalette.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  StudioSegmented<bool>(
                    values: const [true, false],
                    selected: c.playerTranslationInside,
                    label: (v) => v ? 'Inside player' : 'Below player',
                    onChanged: (v) =>
                        _update(c.copyWith(playerTranslationInside: v)),
                  ),
                ],
                const Divider(height: 18, color: StudioPalette.border),
                StudioSwitch(
                  label: 'Show the Quran above',
                  subtitle: c.playerShowAyah
                      ? 'Hidden automatically while the ayah is inside the player'
                      : 'The ayah appears above the player card',
                  value: c.playerShowQuran,
                  onChanged: (v) =>
                      _update(c.copyWith(playerShowQuran: v)),
                ),
                if (c.playerShowQuran)
                  StudioSlider(
                    label: 'Quran position',
                    value: c.quranTextY,
                    min: 20,
                    max: 60,
                    display: (v) => '${v.round()} %',
                    onChanged: (v) =>
                        _update(c.copyWith(quranTextY: v)),
                  ),
                StudioSwitch(
                  label: 'Show remaining time',
                  subtitle: 'How much of the recitation is left',
                  value: c.playerShowRemaining,
                  onChanged: (v) =>
                      _update(c.copyWith(playerShowRemaining: v)),
                ),
                StudioSlider(
                  label: 'Player position',
                  value: c.playerY,
                  min: 2,
                  max: 45,
                  display: (v) => '${v.round()} % from bottom',
                  onChanged: (v) => _update(c.copyWith(playerY: v)),
                ),
                const SizedBox(height: 4),
                const Text(
                  'PLAYER ALIGNMENT',
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 9,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                    color: StudioPalette.muted,
                  ),
                ),
                const SizedBox(height: 8),
                StudioSegmented<PlayerAlign>(
                  values: PlayerAlign.values,
                  selected: c.playerAlign,
                  label: (v) => v.label,
                  onChanged: (v) => _update(c.copyWith(playerAlign: v)),
                ),
                StudioSlider(
                  label: 'Inner spacing',
                  value: c.playerPadding,
                  min: 10,
                  max: 48,
                  display: (v) => '${v.round()} px',
                  onChanged: (v) => _update(c.copyWith(playerPadding: v)),
                ),
                StudioSlider(
                  label: 'Player height',
                  value: c.playerHeight,
                  min: 0.7,
                  max: 1.4,
                  display: (v) => '${(v * 100).round()} %',
                  onChanged: (v) => _update(c.copyWith(playerHeight: v)),
                ),
                StudioSwitch(
                  label: 'Show Ahluquran',
                  subtitle: 'Brand line at the bottom of the player',
                  value: c.playerShowBrand,
                  onChanged: (v) =>
                      _update(c.copyWith(playerShowBrand: v)),
                ),
                if (c.playerShowBrand) ...[
                  const SizedBox(height: 2),
                  TextField(
                    controller: _brand,
                    onChanged: (v) =>
                        _update(c.copyWith(playerBrand: v)),
                    style: const TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 12,
                      color: StudioPalette.text,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Ahluquran',
                      hintStyle: const TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 11,
                        color: StudioPalette.muted,
                      ),
                      filled: true,
                      fillColor: StudioPalette.panelAlt,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: StudioPalette.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide:
                            const BorderSide(color: StudioPalette.border),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                ColorField(
                  label: 'Player accent',
                  color: c.frameColor,
                  onChanged: (v) => _update(c.copyWith(frameColor: v)),
                ),
              ],
            ],
          ),
        ),
        const SectionLabel('Colours'),
        StudioCard(
          child: Column(
            children: [
              ColorField(
                label: 'Quran text',
                color: c.textColor,
                onChanged: (v) => _update(c.copyWith(textColor: v)),
              ),
              ColorField(
                label: 'Active word',
                color: c.highlightColor,
                onChanged: (v) => _update(c.copyWith(highlightColor: v)),
              ),
              ColorField(
                label: 'Ayah marker',
                color: c.verseNumberColor,
                onChanged: (v) => _update(c.copyWith(verseNumberColor: v)),
              ),
              ColorField(
                label: 'Subtitle',
                color: c.translationColor,
                onChanged: (v) => _update(c.copyWith(translationColor: v)),
              ),
            ],
          ),
        ),
        const SectionLabel('Translation style'),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StudioSegmented<TranslationStyle>(
                values: TranslationStyle.values,
                selected: c.translationStyle,
                label: (v) => v.label,
                onChanged: (v) =>
                    _update(c.copyWith(translationStyle: v)),
              ),
              const SizedBox(height: 7),
              Text(
                c.translationStyle.description,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 10,
                  color: StudioPalette.muted,
                ),
              ),
              StudioSlider(
                label: 'Translation size',
                value: c.translationFontSize,
                min: 18,
                max: 64,
                display: (v) => '${v.round()} px',
                onChanged: (v) =>
                    _update(c.copyWith(translationFontSize: v)),
              ),
              StudioSlider(
                label: 'Translation position',
                value: c.translationY,
                min: 60,
                max: 95,
                display: (v) => '${v.round()} %',
                onChanged: (v) => _update(c.copyWith(translationY: v)),
              ),
            ],
          ),
        ),
        const SectionLabel('Background'),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StudioSegmented<BackgroundKind>(
                values: BackgroundKind.values,
                selected: c.backgroundKind,
                label: (v) => switch (v) {
                  BackgroundKind.gradient => 'Gradient',
                  BackgroundKind.solid => 'Solid',
                  BackgroundKind.image => 'Image',
                },
                onChanged: (v) => _update(c.copyWith(backgroundKind: v)),
              ),
              const SizedBox(height: 12),
              if (c.backgroundKind == BackgroundKind.gradient) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: gradientPresets.map((g) {
                    final selected =
                        g.start.toARGB32() == c.backgroundStart.toARGB32() &&
                            g.end.toARGB32() == c.backgroundEnd.toARGB32();
                    return GestureDetector(
                      onTap: () => _update(
                        c.copyWith(
                          backgroundStart: g.start,
                          backgroundEnd: g.end,
                        ),
                      ),
                      child: Container(
                        width: 56,
                        height: 38,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(9),
                          gradient: LinearGradient(
                            colors: [g.start, g.end],
                          ),
                          border: Border.all(
                            color: selected
                                ? StudioPalette.gold
                                : StudioPalette.border,
                            width: selected ? 2 : 1,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                ColorField(
                  label: 'Gradient start',
                  color: c.backgroundStart,
                  onChanged: (v) => _update(c.copyWith(backgroundStart: v)),
                ),
                ColorField(
                  label: 'Gradient end',
                  color: c.backgroundEnd,
                  onChanged: (v) => _update(c.copyWith(backgroundEnd: v)),
                ),
              ] else if (c.backgroundKind == BackgroundKind.solid) ...[
                ColorField(
                  label: 'Background colour',
                  color: c.backgroundStart,
                  onChanged: (v) => _update(c.copyWith(backgroundStart: v)),
                ),
              ] else ...[
                TextField(
                  controller: _imageUrl,
                  keyboardType: TextInputType.url,
                  style: const TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 12,
                    color: StudioPalette.text,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Paste an image URL',
                    hintStyle: const TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 11,
                      color: StudioPalette.muted,
                    ),
                    filled: true,
                    fillColor: StudioPalette.panelAlt,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: StudioPalette.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: StudioPalette.border),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _SmallButton(
                        label: 'Use URL',
                        icon: Icons.link,
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          controller.setBackgroundUrl(_imageUrl.text);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SmallButton(
                        label: _picking ? 'Opening…' : 'Gallery',
                        icon: Icons.photo_library_outlined,
                        onTap: _picking ? null : _pickImage,
                      ),
                    ),
                  ],
                ),
                if (controller.backgroundBytes != null ||
                    (c.backgroundImage?.isNotEmpty ?? false)) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () {
                      controller.clearBackgroundImage();
                      _update(
                        c.copyWith(
                          backgroundKind: BackgroundKind.gradient,
                          clearBackgroundImage: true,
                        ),
                      );
                    },
                    icon: const Icon(Icons.delete_outline,
                        size: 16, color: StudioPalette.muted),
                    label: const Text(
                      'Remove background image',
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 11,
                        color: StudioPalette.muted,
                      ),
                    ),
                  ),
                ],
                StudioSlider(
                  label: 'Dark overlay',
                  value: c.backgroundImageOpacity,
                  min: 0,
                  max: 0.9,
                  display: (v) => '${(v * 100).round()} %',
                  onChanged: (v) =>
                      _update(c.copyWith(backgroundImageOpacity: v)),
                ),
                StudioSlider(
                  label: 'Horizontal focus',
                  value: c.backgroundImageX,
                  min: 0,
                  max: 100,
                  display: (v) => '${v.round()} %',
                  onChanged: (v) =>
                      _update(c.copyWith(backgroundImageX: v)),
                ),
                StudioSlider(
                  label: 'Vertical focus',
                  value: c.backgroundImageY,
                  min: 0,
                  max: 100,
                  display: (v) => '${v.round()} %',
                  onChanged: (v) =>
                      _update(c.copyWith(backgroundImageY: v)),
                ),
              ],
            ],
          ),
        ),
        const SectionLabel('Animation'),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StudioSwitch(
                label: 'Highlight the active word',
                subtitle: 'Follow the reciter word by word',
                value: c.enableHighlight,
                onChanged: (v) => _update(c.copyWith(enableHighlight: v)),
              ),
              if (c.enableHighlight) ...[
                const Divider(height: 18, color: StudioPalette.border),
                StudioSwitch(
                  label: 'Smooth marquee highlight',
                  subtitle:
                      'A soft glow glides horizontally with the reciter',
                  value: c.smoothHighlight,
                  onChanged: (v) =>
                      _update(c.copyWith(smoothHighlight: v)),
                ),
                if (c.smoothHighlight)
                  StudioSlider(
                    label: 'Glow width',
                    value: c.highlightSpread,
                    min: 0.6,
                    max: 4,
                    display: (v) => '${v.toStringAsFixed(1)} words',
                    onChanged: (v) =>
                        _update(c.copyWith(highlightSpread: v)),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickImage() async {
    setState(() => _picking = true);
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2400,
        imageQuality: 92,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      controller.setBackgroundImageBytes(bytes);
      _imageUrl.clear();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open that image.')),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }
}

class _SmallButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  const _SmallButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: StudioPalette.panelAlt,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: StudioPalette.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: StudioPalette.gold),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: StudioPalette.text,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlayerStyleTile extends StatelessWidget {
  final PlayerStyle style;
  final bool selected;
  final VoidCallback onTap;

  const _PlayerStyleTile({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  IconData get _icon => switch (style) {
    PlayerStyle.glass => Icons.blur_on,
    PlayerStyle.gold => Icons.workspace_premium_outlined,
    PlayerStyle.neon => Icons.auto_awesome,
    PlayerStyle.minimal => Icons.circle_outlined,
    PlayerStyle.spotify => Icons.graphic_eq,
    PlayerStyle.apple => Icons.music_note,
    PlayerStyle.soundcloud => Icons.waves,
    PlayerStyle.youtube => Icons.play_circle_fill,
  };

  @override
  Widget build(BuildContext context) {
    final accent = style.accentColor;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 84,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: selected
                ? [accent.withValues(alpha: 0.3), StudioPalette.panelAlt]
                : [StudioPalette.panelAlt, StudioPalette.panelAlt],
          ),
          border: Border.all(
            color: selected ? accent : StudioPalette.border,
            width: selected ? 1.6 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.26),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _icon,
              size: 22,
              color: selected ? accent : StudioPalette.muted,
            ),
            const SizedBox(height: 6),
            Text(
              style.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
                color: selected ? StudioPalette.text : StudioPalette.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _FrameStyleTile extends StatelessWidget {
  final FrameStyle style;
  final bool selected;
  final VoidCallback onTap;

  const _FrameStyleTile({
    required this.style,
    required this.selected,
    required this.onTap,
  });

  IconData get _icon => switch (style) {
    FrameStyle.none => Icons.crop_free,
    FrameStyle.gold => Icons.workspace_premium_outlined,
    FrameStyle.neon => Icons.auto_awesome,
    FrameStyle.glass => Icons.blur_on,
    FrameStyle.ornate => Icons.mosque_outlined,
    FrameStyle.cinema => Icons.movie_filter_outlined,
    FrameStyle.player => Icons.headphones_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 84,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: selected
                ? [
                    StudioPalette.accent.withValues(alpha: 0.34),
                    StudioPalette.panelAlt,
                  ]
                : [StudioPalette.panelAlt, StudioPalette.panelAlt],
          ),
          border: Border.all(
            color: selected ? StudioPalette.gold : StudioPalette.border,
            width: selected ? 1.6 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: StudioPalette.accent.withValues(alpha: 0.22),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _icon,
              size: 22,
              color: selected ? StudioPalette.gold : StudioPalette.muted,
            ),
            const SizedBox(height: 6),
            Text(
              style.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
                color: selected ? StudioPalette.text : StudioPalette.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
