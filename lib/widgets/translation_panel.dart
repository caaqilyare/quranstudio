import 'package:flutter/material.dart';

import '../models.dart';
import '../static_data.dart';
import '../studio_controller.dart';
import 'studio_controls.dart';

class TranslationPanel extends StatelessWidget {
  final StudioController controller;

  const TranslationPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final config = controller.config;
    final translation = controller.translation;
    final languageOptions = translationsFor(config.translationLanguage);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        const SectionLabel('Translations'),
        StudioCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          child: Column(
            children: [
              SettingTile(
                label: 'Language',
                value: translation.languageName,
                sublabel: '${languageOptions.length} translations',
                leadingIcon: Icons.language,
                onTap: () => _pickLanguage(context),
              ),
              const Divider(height: 1, color: StudioPalette.border),
              SettingTile(
                label: 'Translation',
                value: translation.name,
                sublabel:
                    '${translation.languageName} · ${translation.providerLabel}',
                leadingIcon: Icons.translate,
                onTap: () => _pickTranslation(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        StudioCard(
          child: StudioSwitch(
            label: 'Show translation',
            subtitle: 'Display the selected translation under the ayah',
            value: config.showTranslation,
            onChanged: (v) =>
                controller.update(config.copyWith(showTranslation: v)),
          ),
        ),
        const SectionLabel('Subtitle style'),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Highlight mode',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: StudioPalette.muted,
                ),
              ),
              const SizedBox(height: 8),
              StudioSegmented<TranslationHighlight>(
                values: TranslationHighlight.values,
                selected: config.translationHighlightMode,
                label: (v) => v.label,
                onChanged: (v) => controller.update(
                  config.copyWith(translationHighlightMode: v),
                ),
              ),
              const SizedBox(height: 10),
              StudioSlider(
                label: 'Subtitle size',
                value: config.translationFontSize,
                min: 20,
                max: 64,
                display: (v) => '${v.round()} px',
                onChanged: (v) => controller.update(
                  config.copyWith(translationFontSize: v),
                ),
              ),
              StudioSlider(
                label: 'Vertical position',
                value: config.translationY,
                min: 55,
                max: 95,
                display: (v) => '${v.round()} %',
                onChanged: (v) =>
                    controller.update(config.copyWith(translationY: v)),
              ),
              ColorField(
                label: 'Subtitle colour',
                color: config.translationColor,
                onChanged: (c) =>
                    controller.update(config.copyWith(translationColor: c)),
              ),
              ColorField(
                label: 'Highlight colour',
                color: config.translationHighlightColor,
                onChanged: (c) => controller.update(
                  config.copyWith(translationHighlightColor: c),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        StudioCard(
          color: StudioPalette.panelAlt,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline,
                  size: 16, color: StudioPalette.gold),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Translations come from Quran.com, plus the Somali Abdullah Hasan Yaqoub translation from QuranEnc. Word mode follows the reciter word by word; Karaoke follows the verse line.',
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 10,
                    height: 1.45,
                    color: StudioPalette.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final current = controller.config.translationLanguage;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StudioSheet(
          title: 'Translation language',
          maxHeightFactor: 0.72,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: translationLanguages.map((language) {
              final count = translationsFor(language.code).length;
              return PickerTile(
                title: language.name,
                subtitle: '$count translation${count == 1 ? '' : 's'}',
                trailingText: language.code.toUpperCase(),
                selected: language.code == current,
                onTap: () {
                  controller.setTranslationLanguage(language.code);
                  Navigator.pop(ctx);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Future<void> _pickTranslation(BuildContext context) async {
    final current = controller.config.translationId;
    final options = translationsFor(controller.config.translationLanguage);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StudioSheet(
          title: 'Choose a translation',
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: options.length,
            itemBuilder: (ctx, i) {
              final option = options[i];
              return PickerTile(
                title: option.name,
                subtitle: '${option.languageName} · ${option.providerLabel}',
                selected: option.id == current,
                onTap: () {
                  controller.setTranslation(option);
                  Navigator.pop(ctx);
                },
              );
            },
          ),
        );
      },
    );
  }
}
