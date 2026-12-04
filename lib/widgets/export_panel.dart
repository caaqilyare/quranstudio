import 'package:flutter/material.dart';

import '../models.dart';
import '../studio_controller.dart';
import 'studio_controls.dart';

class ExportPanel extends StatelessWidget {
  final StudioController controller;
  final VoidCallback onExport;
  final VoidCallback onShare;

  const ExportPanel({
    super.key,
    required this.controller,
    required this.onExport,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final data = controller.data;
    final duration = Duration(milliseconds: data.durationMs);
    final durationLabel =
        '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
    final tooLong = data.durationMs > 180000;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        const SectionLabel('Export'),
        StudioCard(
          child: Column(
            children: [
              _Row(
                label: 'Passage',
                value:
                    '${controller.surah.name} ${controller.config.verseStart}–${controller.config.verseEnd}',
              ),
              const Divider(height: 18, color: StudioPalette.border),
              _Row(label: 'Reciter', value: controller.reciter.name),
              const Divider(height: 18, color: StudioPalette.border),
              _Row(
                label: 'Translation',
                value: controller.translation.name,
              ),
              const Divider(height: 18, color: StudioPalette.border),
              _Row(
                label: 'Format',
                value:
                    '${controller.config.aspect.label} · ${controller.config.vizMode.label}',
              ),
              const Divider(height: 18, color: StudioPalette.border),
              _Row(
                label: 'Style',
                value: controller.config.frameStyle == FrameStyle.player
                    ? 'Player · ${controller.config.playerStyle.label}'
                    : controller.config.frameStyle.label,
              ),
              const Divider(height: 18, color: StudioPalette.border),
              _Row(
                label: 'Duration',
                value: durationLabel,
                accent: tooLong,
              ),
            ],
          ),
        ),
        const SectionLabel('Quality'),
        StudioCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StudioSegmented<int>(
                values: const [720, 1080, 1440, 2160],
                selected: controller.exportQuality,
                label: (v) => switch (v) {
                  720 => '720p',
                  1080 => '1080p',
                  1440 => '2K',
                  _ => '4K',
                },
                onChanged: controller.setExportQuality,
              ),
              const SizedBox(height: 10),
              StudioSegmented<int>(
                values: const [15, 20, 24, 30, 60],
                selected: controller.exportFps,
                label: (v) => '$v fps',
                onChanged: controller.setExportFps,
              ),
              const SizedBox(height: 10),
              Text(
                '${_qualityLabel(controller.exportQuality)} · H.264 + AAC · ${controller.exportFps} fps',
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 10,
                  color: StudioPalette.muted,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                '20–30 fps at 1080p exports fastest. 4K and 60 fps look sharper '
                'and smoother but take much longer on a phone.',
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 9,
                  height: 1.4,
                  color: StudioPalette.muted,
                ),
              ),
              const Divider(height: 18, color: StudioPalette.border),
              StudioSwitch(
                label: 'Hardware encoder',
                subtitle: 'Faster. Turn off if the video flickers.',
                value: controller.exportHardware,
                onChanged: controller.setExportHardware,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (tooLong)
          StudioCard(
            color: const Color(0xFF2A0D12),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.warning_amber_rounded,
                    size: 17, color: Color(0xFFF87171)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mobile export is limited to 3 minutes. Pick a shorter ayah range to keep rendering fast.',
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 11,
                      height: 1.45,
                      color: Color(0xFFFCA5A5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        AccentButton(
          label: controller.exporting ? 'Rendering…' : 'Export MP4 video',
          icon: Icons.movie_creation_outlined,
          expanded: true,
          onPressed:
              controller.exporting || data.verses.isEmpty || tooLong
                  ? null
                  : onExport,
        ),
        const SizedBox(height: 12),
        const StudioCard(
          color: StudioPalette.panelAlt,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.photo_library_outlined,
                  size: 16, color: StudioPalette.gold),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'The finished MP4 is saved to your Gallery in the “Quran Studio” album and stays available to share from here.',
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
        if (controller.exportError != null) ...[
          const SizedBox(height: 12),
          StudioCard(
            color: const Color(0xFF2A0D12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline,
                    size: 17, color: Color(0xFFF87171)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    controller.exportError!,
                    style: const TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 11,
                      height: 1.45,
                      color: Color(0xFFFCA5A5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (controller.lastExportPath != null) ...[
          const SectionLabel('Last export'),
          StudioCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.check_circle,
                        size: 18, color: Color(0xFF4ADE80)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        controller.lastExportPath!.split('/').last,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: StudioPalette.text,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: AccentButton(
                    label: 'Share video',
                    icon: Icons.ios_share,
                    expanded: true,
                    onPressed: onShare,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

String _qualityLabel(int quality) => switch (quality) {
  720 => '720p',
  1080 => '1080p',
  1440 => '2K',
  _ => '4K',
};

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final bool accent;

  const _Row({required this.label, required this.value, this.accent = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 86,
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 8,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
              color: StudioPalette.muted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Lato',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: accent ? const Color(0xFFFCA5A5) : StudioPalette.text,
            ),
          ),
        ),
      ],
    );
  }
}
