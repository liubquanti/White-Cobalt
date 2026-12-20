import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import 'cards.dart';
import 'svg_icon.dart';

/// Icon + title + optional subtitle. Dims itself when [active] is false.
class _TileLabel extends StatelessWidget {
  const _TileLabel({required this.icon, required this.title, this.subtitle, this.active = true});

  final String icon;
  final String title;
  final String? subtitle;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SvgIcon(icon, color: active ? AppColors.textPrimary : AppColors.textDisabled),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.tileTitle.copyWith(
                  color: active ? AppColors.textPrimary : AppColors.textMuted,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: AppTextStyles.caption.copyWith(
                    color: active ? AppColors.textSecondary : AppColors.textDisabled,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Settings row with a switch. The whole row is tappable.
class SwitchTile extends StatelessWidget {
  const SwitchTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Expanded(child: _TileLabel(icon: icon, title: title, subtitle: subtitle, active: value)),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// Settings row that opens another page.
class NavTile extends StatelessWidget {
  const NavTile({super.key, required this.icon, required this.title, required this.onTap});

  final String icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(child: _TileLabel(icon: icon, title: title)),
          const Icon(Icons.chevron_right, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

/// Settings row with a compact dropdown on the right.
class DropdownTile extends StatelessWidget {
  const DropdownTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String icon;
  final String title;
  final String subtitle;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  static const _width = 70.0;
  static const _height = 40.0;
  static const _borderWidth = 1.5;
  static const _iconSize = 22.0;

  /// Gap between the arrow and the field's right edge (border + old padding).
  static const _iconEnd = 6.5;

  /// alignedDropdown ends the button content 4px before the field's edge.
  static const _alignedEnd = 4.0;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(child: _TileLabel(icon: icon, title: title, subtitle: subtitle)),
          const SizedBox(width: 5),
          // The popup menu and the hover/splash ink are both sized to the
          // DropdownButton, so the button fills the whole field (the border is
          // painted on top). alignedDropdown makes the menu exactly as wide as
          // the field; menu items are centred in it.
          SizedBox(
            width: _width,
            height: _height,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border, width: _borderWidth),
                borderRadius: AppRadii.smallBorder,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: ButtonTheme.fromButtonThemeData(
                  data: ButtonTheme.of(context).copyWith(alignedDropdown: true),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: options.contains(value) ? value : options.first,
                      isExpanded: true,
                      borderRadius: AppRadii.smallBorder,
                      alignment: AlignmentDirectional.centerEnd,
                      dropdownColor: AppColors.surface,
                      icon: const Padding(
                        padding: EdgeInsetsDirectional.only(end: _iconEnd - _alignedEnd),
                        child: SvgIcon(
                          AppIcons.selector,
                          size: _iconSize,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontFamily: 'NotoSansMono',
                      ),
                      selectedItemBuilder: (context) => [
                        for (final option in options)
                          _OneLine(option, alignment: AlignmentDirectional.centerEnd),
                      ],
                      items: [
                        for (final option in options)
                          DropdownMenuItem(
                            value: option,
                            alignment: AlignmentDirectional.center,
                            child: _OneLine(option, alignment: AlignmentDirectional.center),
                          ),
                      ],
                      onChanged: (v) {
                        if (v != null) onChanged(v);
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Single-line text placed by [alignment] in its slot. It may extend past the
/// slot's edges (into the 16px alignedDropdown insets) instead of being
/// clipped or wrapped, which the narrow dropdown field needs.
class _OneLine extends StatelessWidget {
  const _OneLine(this.text, {required this.alignment});

  final String text;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    // The dropdown button hands its selected item tight constraints (the full
    // field height), so centre explicitly instead of relying on the parent.
    return Align(
      alignment: alignment,
      child: SizedBox(
        height: 24,
        // Loose in both axes: a tight 24px height would make the (shorter)
        // text line paint at the top of the box instead of centred.
        child: OverflowBox(
          minWidth: 0,
          maxWidth: double.infinity,
          minHeight: 0,
          maxHeight: double.infinity,
          alignment: alignment,
          child: Text(text, maxLines: 1, softWrap: false),
        ),
      ),
    );
  }
}
