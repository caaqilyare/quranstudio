import 'package:flutter/material.dart';

import '../models.dart';
import '../static_data.dart';
import '../studio_controller.dart';
import 'studio_controls.dart';

class AudioPanel extends StatefulWidget {
  final StudioController controller;

  const AudioPanel({super.key, required this.controller});

  @override
  State<AudioPanel> createState() => _AudioPanelState();
}

class _AudioPanelState extends State<AudioPanel> {
  late final TextEditingController _urlController = TextEditingController(
    text: widget.controller.config.customAudioUrl ?? '',
  );

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final config = controller.config;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        const SectionLabel('Audio'),
        StudioSegmented<AudioSource>(
          values: AudioSource.values,
          selected: config.audioSource,
          label: (v) => v == AudioSource.reciter ? 'Library' : 'Custom',
          onChanged: (v) {
            if (v == AudioSource.custom) {
              controller.update(config.copyWith(audioSource: v));
            } else {
              controller.setAudioSource(v);
            }
          },
        ),
        const SizedBox(height: 12),
        if (config.audioSource == AudioSource.reciter) ...[
          StudioCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
            child: SettingTile(
              label: 'Reciter',
              value: controller.reciter.name,
              sublabel: 'Quran.com QDC library',
              leadingIcon: Icons.graphic_eq,
              onTap: () => _pickReciter(context),
            ),
          ),
          const SizedBox(height: 12),
          StudioCard(
            color: StudioPalette.panelAlt,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.auto_awesome,
                    size: 16, color: StudioPalette.gold),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'The reciter’s real word timings are used to move the highlight in perfect sync with the audio.',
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
        ] else ...[
          StudioCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AUDIO URL',
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 9,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w700,
                    color: StudioPalette.muted,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  style: const TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 12,
                    color: StudioPalette.text,
                  ),
                  decoration: InputDecoration(
                    hintText: 'https://example.com/recitation.mp3',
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
                SizedBox(
                  width: double.infinity,
                  child: AccentButton(
                    label: 'Load audio',
                    icon: Icons.download,
                    expanded: true,
                    onPressed: controller.loading
                        ? null
                        : () {
                            FocusScope.of(context).unfocus();
                            controller.setCustomAudio(_urlController.text);
                          },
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
                    'Custom audio has no word timings, so the selected words are spread evenly across the track. Use a direct MP3, M4A or WAV link.',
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
        const SectionLabel('Preview'),
        StudioCard(
          child: Row(
            children: [
              IconCircleButton(
                icon: controller.audio.playing.value
                    ? Icons.pause
                    : Icons.play_arrow,
                filled: true,
                onPressed: controller.loading ? null : controller.togglePlayback,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Listen before you export',
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: StudioPalette.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      controller.loading
                          ? 'Loading audio…'
                          : 'The preview follows the recitation.',
                      style: const TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 10,
                        color: StudioPalette.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickReciter(BuildContext context) async {
    final controller = widget.controller;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StudioSheet(
          title: 'Choose a reciter',
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: reciters.length,
            itemBuilder: (ctx, i) {
              final r = reciters[i];
              return PickerTile(
                title: r.name,
                subtitle: 'Quran.com QDC',
                selected: r.id == controller.config.reciterId &&
                    controller.config.audioSource == AudioSource.reciter,
                onTap: () {
                  controller.setReciter(r);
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
