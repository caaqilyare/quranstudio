import 'package:flutter/material.dart';

import '../studio_controller.dart';
import '../surah_data.dart';
import 'studio_controls.dart';

class SelectionPanel extends StatelessWidget {
  final StudioController controller;

  const SelectionPanel({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final surah = controller.surah;
    final config = controller.config;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        const SectionLabel('Selection'),
        StudioCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              SettingTile(
                label: 'Surah',
                value: '${surah.number}. ${surah.name}',
                sublabel: '${surah.arabic} · ${surah.verses} ayahs',
                leading: _SurahNumber(number: surah.number),
                onTap: () => _pickSurah(context, controller),
              ),
              const Divider(height: 1, color: StudioPalette.border),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: _VerseDropdown(
                        label: 'From',
                        value: config.verseStart,
                        max: surah.verses,
                        onChanged: (v) =>
                            controller.setVerseRange(v, config.verseEnd),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _VerseDropdown(
                        label: 'To',
                        value: config.verseEnd,
                        max: surah.verses,
                        onChanged: (v) =>
                            controller.setVerseRange(config.verseStart, v),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: controller.randomizeSelection,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: StudioPalette.panel,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: StudioPalette.border),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shuffle, size: 17, color: StudioPalette.gold),
                SizedBox(width: 8),
                Text(
                  'Surprise me with a random passage',
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: StudioPalette.text,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SectionLabel('Quick ranges'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _RangeChip(
              label: '1 – 3',
              onTap: () => controller.setVerseRange(1, 3),
            ),
            _RangeChip(
              label: '1 – 7',
              onTap: () => controller.setVerseRange(1, 7),
            ),
            _RangeChip(
              label: '1 – 10',
              onTap: () => controller.setVerseRange(1, 10),
            ),
            _RangeChip(
              label: 'Full surah',
              onTap: () =>
                  controller.setVerseRange(1, controller.surah.verses),
            ),
          ],
        ),
        const SectionLabel('Current selection'),
        StudioCard(
          child: Row(
            children: [
              Expanded(
                child: _Summary(
                  label: 'Surah',
                  value: surah.name,
                  sub: surah.arabic,
                ),
              ),
              Container(width: 1, height: 34, color: StudioPalette.border),
              Expanded(
                child: _Summary(
                  label: 'Ayahs',
                  value:
                      '${config.verseStart} – ${config.verseEnd}',
                  sub: '${config.verseEnd - config.verseStart + 1} selected',
                ),
              ),
              Container(width: 1, height: 34, color: StudioPalette.border),
              Expanded(
                child: _Summary(
                  label: 'Revealed',
                  value: surah.revelation == 'makkah' ? 'Makkah' : 'Madinah',
                  sub: '${surah.verses} total',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickSurah(
    BuildContext context,
    StudioController controller,
  ) async {
    final search = TextEditingController();
    String query = '';
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            final filtered = surahs.where((s) {
              final q = query.trim().toLowerCase();
              if (q.isEmpty) return true;
              return s.number.toString().contains(q) ||
                  s.name.toLowerCase().contains(q) ||
                  s.arabic.contains(query.trim());
            }).toList();
            return StudioSheet(
              title: 'Choose a surah',
              search: SearchField(
                controller: search,
                hint: 'Search by name, number or Arabic',
                onChanged: (v) => setState(() => query = v),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: filtered.length,
                itemBuilder: (ctx, i) {
                  final s = filtered[i];
                  return PickerTile(
                    title: '${s.number}. ${s.name}',
                    subtitle: '${s.arabic} · ${s.verses} ayahs',
                    trailingText:
                        s.revelation == 'makkah' ? 'Makkah' : 'Madinah',
                    selected: s.number == controller.config.surahId,
                    onTap: () {
                      controller.selectSurah(s);
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            );
          },
        );
      },
    );
    search.dispose();
  }
}

class _SurahNumber extends StatelessWidget {
  final int number;
  const _SurahNumber({required this.number});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: StudioPalette.panelAlt,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: StudioPalette.border),
      ),
      alignment: Alignment.center,
      child: Text(
        '$number',
        style: const TextStyle(
          fontFamily: 'Lato',
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: StudioPalette.gold,
        ),
      ),
    );
  }
}

class _VerseDropdown extends StatelessWidget {
  final String label;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  const _VerseDropdown({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: StudioPalette.panelAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: StudioPalette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 9,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
              color: StudioPalette.muted,
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value.clamp(1, max),
              isExpanded: true,
              isDense: true,
              dropdownColor: StudioPalette.panel,
              menuMaxHeight: 320,
              icon: const Icon(Icons.expand_more,
                  size: 18, color: StudioPalette.muted),
              style: const TextStyle(
                fontFamily: 'Lato',
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: StudioPalette.text,
              ),
              items: List.generate(
                max,
                (i) => DropdownMenuItem(
                  value: i + 1,
                  child: Text('${i + 1}'),
                ),
              ),
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _RangeChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: StudioPalette.panel,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: StudioPalette.border),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: 'Lato',
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: StudioPalette.text,
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final String label;
  final String value;
  final String sub;

  const _Summary({required this.label, required this.value, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontFamily: 'Lato',
            fontSize: 8,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
            color: StudioPalette.muted,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Lato',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: StudioPalette.text,
          ),
        ),
        Text(
          sub,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Lato',
            fontSize: 9,
            color: StudioPalette.muted,
          ),
        ),
      ],
    );
  }
}
