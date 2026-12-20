import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Pill-style segmented control (download mode, instance source tabs).
///
/// The highlight is a single indicator that slides between segments. By
/// default it animates to [selected] whenever that changes; pass [position]
/// to drive it directly instead (e.g. from a TabController's animation, so it
/// follows the finger while swiping between pages).
class SegmentedSwitch<T> extends StatelessWidget {
  const SegmentedSwitch({
    super.key,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.height = 32,
    this.position,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;

  /// Null disables the whole control.
  final ValueChanged<T>? onSelected;
  final double height;

  /// Fractional index of the highlight (0 = first segment, 1 = second, ...).
  /// When null the highlight animates to [selected] on its own.
  final double? position;

  static const _duration = Duration(milliseconds: 220);
  static final _radius = BorderRadius.circular(9);

  @override
  Widget build(BuildContext context) {
    final enabled = onSelected != null;
    final selectedIndex = values.indexOf(selected);

    Widget indicator(double pos) {
      final n = values.length;
      return Align(
        alignment: Alignment(n > 1 ? -1 + 2 * pos / (n - 1) : 0, 0),
        child: FractionallySizedBox(
          widthFactor: 1 / n,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(color: AppColors.selected, borderRadius: _radius),
          ),
        ),
      );
    }

    final highlighted = position?.round() ?? selectedIndex;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadii.cardBorder,
        border: Border.all(color: enabled ? AppColors.border : const Color(0x0AFFFFFF), width: 1.5),
      ),
      child: Stack(
        children: [
          if (enabled && selectedIndex >= 0)
            Positioned.fill(
              child: position != null
                  ? indicator(position!.clamp(0, values.length - 1).toDouble())
                  : TweenAnimationBuilder<double>(
                      tween: Tween(end: selectedIndex.toDouble()),
                      duration: _duration,
                      curve: Curves.easeOutCubic,
                      builder: (_, pos, __) => indicator(pos),
                    ),
            ),
          Row(
            children: [
              for (var i = 0; i < values.length; i++)
                Expanded(
                  child: Material(
                    type: MaterialType.transparency,
                    borderRadius: _radius,
                    child: InkWell(
                      borderRadius: _radius,
                      onTap: enabled ? () => onSelected!(values[i]) : null,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            labelOf(values[i]),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: enabled && i == highlighted ? FontWeight.bold : FontWeight.normal,
                              color: enabled ? AppColors.textPrimary : AppColors.textDisabled,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
