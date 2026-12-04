import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../static_data.dart';

class StudioPalette {
  static const bg = Color(0xFF09090B);
  static const panel = Color(0xFF18181B);
  static const panelAlt = Color(0xFF111113);
  static const border = Color(0xFF27272A);
  static const text = Color(0xFFF4F4F5);
  static const muted = Color(0xFFA1A1AA);
  static const accent = Color(0xFFA3004C);
  static const accentBright = Color(0xFFE11D48);
  static const gold = Color(0xFFE6C87A);
  static const goldSoft = Color(0xFFF6E3B0);
  static const glass = Color(0x14FFFFFF);

  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF43F5E), accent, Color(0xFF6D0B33)],
  );

  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [goldSoft, gold, Color(0xFFB8892F)],
  );
}

class SectionLabel extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SectionLabel(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 15,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [StudioPalette.gold, StudioPalette.accentBright],
              ),
              borderRadius: BorderRadius.circular(3),
              boxShadow: [
                BoxShadow(
                  color: StudioPalette.accentBright.withValues(alpha: 0.35),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: const TextStyle(
                fontFamily: 'Lato',
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.7,
                color: StudioPalette.text,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class StudioCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color? color;

  const StudioCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        gradient: color == null
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1B1B1F), Color(0xFF131316)],
              )
            : null,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color == null
              ? Colors.white.withValues(alpha: 0.07)
              : StudioPalette.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class SettingTile extends StatelessWidget {
  final String label;
  final String value;
  final String? sublabel;
  final IconData? leadingIcon;
  final Widget? leading;
  final VoidCallback? onTap;

  const SettingTile({
    super.key,
    required this.label,
    required this.value,
    this.sublabel,
    this.leadingIcon,
    this.leading,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            if (leading != null)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: leading!,
              )
            else if (leadingIcon != null)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Icon(leadingIcon, size: 18, color: StudioPalette.gold),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 10,
                      letterSpacing: 1.2,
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
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: StudioPalette.text,
                    ),
                  ),
                  if (sublabel != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      sublabel!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 11,
                        color: StudioPalette.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.expand_more,
                size: 20,
                color: StudioPalette.muted,
              ),
          ],
        ),
      ),
    );
  }
}

class StudioSegmented<T> extends StatelessWidget {
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  final bool dense;

  const StudioSegmented({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: StudioPalette.panelAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: StudioPalette.border),
      ),
      child: Row(
        children: values.map((value) {
          final isSelected = value == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: EdgeInsets.symmetric(vertical: dense ? 7 : 9),
                decoration: BoxDecoration(
                  color: isSelected ? null : Colors.transparent,
                  gradient: isSelected
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            StudioPalette.accentBright.withValues(alpha: 0.38),
                            StudioPalette.accent.withValues(alpha: 0.28),
                          ],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: isSelected
                        ? StudioPalette.accentBright.withValues(alpha: 0.65)
                        : Colors.transparent,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: StudioPalette.accent.withValues(alpha: 0.28),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  label(value),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: dense ? 10 : 11,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    letterSpacing: 0.4,
                    color: isSelected
                        ? StudioPalette.text
                        : StudioPalette.muted,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class StudioSlider extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final String Function(double) display;
  final ValueChanged<double> onChanged;

  const StudioSlider({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.display,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: StudioPalette.muted,
                ),
              ),
            ),
            Text(
              display(value),
              style: const TextStyle(
                fontFamily: 'Lato',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: StudioPalette.gold,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 3,
            activeTrackColor: StudioPalette.accentBright,
            inactiveTrackColor: StudioPalette.border,
            thumbColor: StudioPalette.text,
            overlayColor: StudioPalette.accent.withValues(alpha: 0.2),
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class StudioSwitch extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const StudioSwitch({
    super.key,
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: StudioPalette.text,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 10,
                      color: StudioPalette.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: StudioPalette.accent,
            activeThumbColor: Colors.white,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class ColorField extends StatelessWidget {
  final String label;
  final Color color;
  final ValueChanged<Color> onChanged;

  const ColorField({
    super.key,
    required this.label,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () async {
        final picked = await showColorPicker(context, color);
        if (picked != null) onChanged(picked);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: StudioPalette.muted,
                ),
              ),
            ),
            Text(
              _hex(color),
              style: const TextStyle(
                fontFamily: 'Lato',
                fontSize: 11,
                color: StudioPalette.muted,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 16, color: StudioPalette.muted),
          ],
        ),
      ),
    );
  }
}

String _hex(Color color) {
  final v = color.toARGB32();
  return '#${v.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
}

Future<Color?> showColorPicker(BuildContext context, Color initial) {
  return showDialog<Color>(
    context: context,
    builder: (_) => _ColorPickerDialog(initial: initial),
  );
}

class _ColorPickerDialog extends StatefulWidget {
  final Color initial;
  const _ColorPickerDialog({required this.initial});

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late Color _color = widget.initial;
  late final TextEditingController _hexController = TextEditingController(
    text: _hex(widget.initial),
  );

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  void _select(Color c) {
    setState(() {
      _color = c;
      _hexController.text = _hex(c);
    });
  }

  void _applyHex(String value) {
    var text = value.trim().replaceAll('#', '');
    if (text.length == 6) text = 'FF$text';
    if (text.length != 8) return;
    final parsed = int.tryParse(text, radix: 16);
    if (parsed == null) return;
    setState(() => _color = Color(parsed));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: StudioPalette.panel,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Pick a colour',
        style: TextStyle(
          fontFamily: 'Lato',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: StudioPalette.text,
        ),
      ),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 54,
              decoration: BoxDecoration(
                color: _color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: StudioPalette.border),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: swatchColors.map((c) {
                final selected = c.toARGB32() == _color.toARGB32();
                return GestureDetector(
                  onTap: () => _select(c),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.18),
                        width: selected ? 2.5 : 1,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _hexController,
              onSubmitted: _applyHex,
              style: const TextStyle(
                fontFamily: 'Lato',
                color: StudioPalette.text,
                fontSize: 14,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[#0-9a-fA-F]')),
                LengthLimitingTextInputFormatter(9),
              ],
              decoration: InputDecoration(
                labelText: 'Hex colour',
                labelStyle: const TextStyle(
                  fontFamily: 'Lato',
                  color: StudioPalette.muted,
                ),
                filled: true,
                fillColor: StudioPalette.panelAlt,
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
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: StudioPalette.accent),
          onPressed: () => Navigator.pop(context, _color),
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

class StudioSheet extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? search;
  final double maxHeightFactor;

  const StudioSheet({
    super.key,
    required this.title,
    required this.child,
    this.search,
    this.maxHeightFactor = 0.82,
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * maxHeightFactor;
    return Container(
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF1D1D21), Color(0xFF121214)],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: Color(0x22FFFFFF))),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: StudioPalette.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: StudioPalette.text,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: StudioPalette.muted),
                ),
              ],
            ),
          ),
          if (search != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: search!,
            ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class PickerTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? trailingText;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  const PickerTile({
    super.key,
    required this.title,
    this.subtitle,
    this.trailingText,
    required this.selected,
    required this.onTap,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: StudioPalette.border, width: 0.5),
          ),
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: StudioPalette.text,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontFamily: 'Lato',
                        fontSize: 11,
                        color: StudioPalette.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailingText != null)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  trailingText!,
                  style: const TextStyle(
                    fontFamily: 'Lato',
                    fontSize: 11,
                    color: StudioPalette.muted,
                  ),
                ),
              ),
            if (selected)
              const Icon(Icons.check_circle, color: StudioPalette.gold, size: 20)
            else
              const Icon(Icons.circle_outlined,
                  color: StudioPalette.border, size: 20),
          ],
        ),
      ),
    );
  }
}

class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  const SearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(
        fontFamily: 'Lato',
        color: StudioPalette.text,
        fontSize: 14,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontFamily: 'Lato',
          color: StudioPalette.muted,
          fontSize: 13,
        ),
        prefixIcon: const Icon(Icons.search, color: StudioPalette.muted, size: 20),
        filled: true,
        fillColor: StudioPalette.panelAlt,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StudioPalette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StudioPalette.border),
        ),
      ),
    );
  }
}

class AccentButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool expanded;

  const AccentButton({
    super.key,
    required this.label,
    required this.icon,
    this.onPressed,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      decoration: BoxDecoration(
        gradient: StudioPalette.accentGradient,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: StudioPalette.accent.withValues(alpha: 0.45),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Lato',
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
    return Opacity(
      opacity: onPressed == null ? 0.45 : 1,
      child: GestureDetector(
        onTap: onPressed,
        child: expanded
            ? SizedBox(width: double.infinity, child: Center(child: child))
            : child,
      ),
    );
  }
}

class IconCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final bool filled;

  const IconCircleButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.size = 44,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: filled ? null : StudioPalette.panel,
          gradient: filled ? StudioPalette.accentGradient : null,
          shape: BoxShape.circle,
          border: Border.all(
            color: filled
                ? StudioPalette.accentBright.withValues(alpha: 0.7)
                : StudioPalette.border,
          ),
          boxShadow: filled
              ? [
                  BoxShadow(
                    color: StudioPalette.accent.withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Icon(icon, size: size * 0.44, color: StudioPalette.text),
      ),
    );
    return GestureDetector(
      onTap: onPressed,
      child: tooltip == null ? button : Tooltip(message: tooltip!, child: button),
    );
  }
}
