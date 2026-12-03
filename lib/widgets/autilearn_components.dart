import 'package:flutter/material.dart';
import '../app_colors.dart';

/// Reusable AutiLearn controls styled from the supplied Figma component sheet.
/// Components keep the same shape, spacing, states and touch behaviour app-wide.

enum AutiButtonStyle { primary, secondary, outline, soft, yellow }

class AutiButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AutiButtonStyle style;
  final double height;
  final bool expanded;

  /// When false (the default) and an icon is available the button shows the
  /// icon only. Children in this app cannot read, so an icon has to carry the
  /// meaning; [label] stays for screen readers and parents.
  final bool showLabel;

  const AutiButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = AutiButtonStyle.primary,
    this.height = 54,
    this.expanded = true,
    this.showLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = switch (style) {
      AutiButtonStyle.primary => AppColors.primaryDark,
      AutiButtonStyle.secondary => Colors.white,
      AutiButtonStyle.outline => Colors.white,
      AutiButtonStyle.soft => AppColors.softBlue,
      AutiButtonStyle.yellow => AppColors.sunshine,
    };
    final fg = switch (style) {
      AutiButtonStyle.primary => Colors.white,
      AutiButtonStyle.secondary => AppColors.primaryDark,
      AutiButtonStyle.outline => AppColors.primaryDark,
      AutiButtonStyle.soft => AppColors.primaryDark,
      AutiButtonStyle.yellow => AppColors.text,
    };
    final border = style == AutiButtonStyle.outline
        ? AppColors.primary
        : Colors.transparent;
    final iconOnly = icon != null && !showLabel;
    final button = SizedBox(
      height: height,
      width: expanded ? double.infinity : null,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(17),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(17),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: border, width: 1.4),
              boxShadow: style == AutiButtonStyle.primary ||
                      style == AutiButtonStyle.yellow
                  ? [
                      BoxShadow(
                        color: fg.withValues(alpha: .10),
                        blurRadius: 0,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : const [],
            ),
            child: Row(
              mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: iconOnly ? 27 : 21, color: fg),
                  if (!iconOnly) const SizedBox(width: 9),
                ],
                if (icon == null || showLabel)
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: onPressed == null ? AppColors.mutedText : fg,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      child: button,
    );
  }
}

class AutiAudioButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  final bool compact;

  const AutiAudioButton({
    super.key,
    required this.onPressed,
    this.label = 'Listen',
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: const Color(0xFFEAF0FF),
      borderRadius: BorderRadius.circular(compact ? 22 : 15),
      border: Border.all(color: const Color(0xFFD6E0FF), width: 1.4),
    );
    return Semantics(
      button: true,
      label: '$label. Replay spoken instruction.',
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(compact ? 22 : 15),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(compact ? 22 : 15),
          child: Container(
            width: compact ? 46 : double.infinity,
            height: compact ? 46 : 50,
            decoration: decoration,
            child: Icon(
              Icons.volume_up_rounded,
              color: AppColors.primaryDark,
              size: compact ? 23 : 26,
            ),
          ),
        ),
      ),
    );
  }
}

class AutiIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final String label;
  final Color background;
  final Color foreground;
  final double size;

  const AutiIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.label,
    this.background = Colors.white,
    this.foreground = AppColors.primaryDark,
    this.size = 50,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Tooltip(
          message: label,
          child: Material(
            color: background,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A29344D),
                      blurRadius: 7,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(icon, color: foreground, size: 24),
              ),
            ),
          ),
        ),
      );
}

class AutiChoiceCard extends StatelessWidget {
  final Widget child;
  final String label;
  final bool selected;
  final bool? correct;
  final bool enabled;
  final VoidCallback onTap;

  const AutiChoiceCard({
    super.key,
    required this.child,
    required this.label,
    required this.selected,
    required this.onTap,
    this.correct,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final fill = correct == true
        ? AppColors.successSurface
        : correct == false
            ? const Color(0xFFFFF7E3)
            : selected
                ? const Color(0xFFEAF0FF)
                : Colors.white;
    final stroke = correct == true
        ? AppColors.successText
        : correct == false
            ? const Color(0xFFD9B65C)
            : selected
                ? AppColors.primaryDark
                : AppColors.border;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      child: Material(
        color: fill,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(20),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: stroke,
                width: selected || correct == true ? 2.4 : 1.2,
              ),
            ),
            child: Stack(
              children: [
                Center(child: child),
                if (selected || correct == true)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 13,
                      backgroundColor: correct == true
                          ? AppColors.successText
                          : correct == false
                              ? const Color(0xFFB58C31)
                              : AppColors.primaryDark,
                      child: Icon(
                        correct == true
                            ? Icons.check_rounded
                            : correct == false
                                ? Icons.refresh_rounded
                                : Icons.circle,
                        color: Colors.white,
                        size: correct == true || correct == false ? 17 : 8,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AutiProgressBar extends StatelessWidget {
  final double value;
  final String? label;
  final String? count;

  const AutiProgressBar({
    super.key,
    required this.value,
    this.label,
    this.count,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || count != null)
            Row(
              children: [
                if (label != null)
                  Expanded(
                    child: Text(
                      label!,
                      style: const TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                if (count != null)
                  Text(
                    count!,
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          if (label != null || count != null) const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: value.clamp(0, 1).toDouble(),
              minHeight: 9,
              backgroundColor: AppColors.border,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      );
}

class AutiStepDots extends StatelessWidget {
  final int count;
  final int activeIndex;

  const AutiStepDots({
    super.key,
    required this.count,
    required this.activeIndex,
  });

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          count,
          (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == activeIndex ? 22 : 9,
            height: 9,
            decoration: BoxDecoration(
              color: i == activeIndex ? AppColors.primaryDark : AppColors.softBlue,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      );
}

class AutiFeedbackCard extends StatelessWidget {
  final String title;
  final String message;
  final bool positive;
  final IconData icon;

  const AutiFeedbackCard({
    super.key,
    required this.title,
    required this.message,
    this.positive = true,
    this.icon = Icons.star_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final bg = positive ? AppColors.successSurface : const Color(0xFFEAF0FF);
    final fg = positive ? AppColors.successText : AppColors.primaryDark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: fg.withValues(alpha: .18)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .8),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: fg, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: fg, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(message, style: const TextStyle(color: AppColors.text, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AutiSettingTile extends StatelessWidget {
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  const AutiSettingTile({
    super.key,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(description, style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
                ],
              ),
            ),
            Switch.adaptive(
              value: value,
              onChanged: onChanged,
              activeThumbColor: AppColors.primaryDark,
            ),
          ],
        ),
      );
}


class AutiBottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const AutiBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  static const _items = [
    (Icons.home_rounded, 'Home'),
    (Icons.menu_book_rounded, 'Learn'),
    (Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
          boxShadow: const [
            BoxShadow(color: Color(0x0A29344D), blurRadius: 12, offset: Offset(0, -3)),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: List.generate(_items.length, (index) {
              final selected = index == selectedIndex;
              final item = _items[index];
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: selected,
                  label: item.$2,
                  child: InkWell(
                    onTap: () => onSelected(index),
                    borderRadius: BorderRadius.circular(17),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? const Color(0xFFEAF0FF) : Colors.transparent,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(item.$1,
                            color: selected ? AppColors.primaryDark : AppColors.mutedText,
                            size: 22),
                          const SizedBox(height: 3),
                          Text(item.$2,
                            style: TextStyle(
                              color: selected ? AppColors.primaryDark : AppColors.mutedText,
                              fontSize: 11,
                              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                            )),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      );
}


class AutiSliderTile extends StatelessWidget {
  final String title;
  final String description;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String valueLabel;
  final ValueChanged<double> onChanged;

  const AutiSliderTile({
    super.key,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
    required this.valueLabel,
    this.min = 0,
    this.max = 1,
    this.divisions = 10,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title,
                  style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w800))),
                Text(valueLabel,
                  style: const TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 3),
            Text(description,
              style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
            Slider(
              value: value.clamp(min, max).toDouble(),
              min: min,
              max: max,
              divisions: divisions,
              activeColor: AppColors.primaryDark,
              inactiveColor: AppColors.softBlue,
              onChanged: onChanged,
            ),
          ],
        ),
      );
}
