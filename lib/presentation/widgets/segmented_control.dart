import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/constants.dart';

/// A choice between a few options, as in macOS: a grey track with the
/// selected segment raised in white. All segments are equally wide.
class SegmentedControl<T extends Object> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  /// The label of each option, in order. At least two.
  final Map<T, String> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  static const _inset = 2.0;
  static const _duration = Duration(milliseconds: 180);
  static final _thumbRadius = BorderRadius.circular(kRadius - _inset);

  @override
  Widget build(BuildContext context) {
    final index = segments.keys.toList().indexOf(selected);

    return Container(
      height: kControlHeight,
      padding: const EdgeInsets.all(_inset),
      decoration: BoxDecoration(
        color: AppColors.segmentTrack,
        borderRadius: BorderRadius.circular(kRadius),
      ),
      child: IntrinsicWidth(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: AnimatedAlign(
                duration: _duration,
                curve: Curves.easeOut,
                // From -1 for the first segment to 1 for the last.
                alignment: AlignmentDirectional(
                    index * 2 / (segments.length - 1) - 1, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / segments.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: _thumbRadius,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 2.5,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: Row(
                children: [
                  for (final MapEntry(key: value, value: label)
                      in segments.entries)
                    Expanded(child: _segment(value, label)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _segment(T value, String label) {
    final isSelected = value == selected;

    return Semantics(
      selected: isSelected,
      button: true,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        borderRadius: _thumbRadius,
        hoverColor: Colors.transparent,
        focusColor: AppColors.primary.withValues(alpha: 0.16),
        onTap: isSelected ? () {} : () => onChanged(value),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            label,
            // The same weight for all, so the control keeps its width.
            style: kDefaultTextStyle.copyWith(
              fontWeight: FontWeight.w500,
              color: isSelected ? AppColors.text : AppColors.textMuted,
            ),
            maxLines: 1,
          ),
        ),
      ),
    );
  }
}
