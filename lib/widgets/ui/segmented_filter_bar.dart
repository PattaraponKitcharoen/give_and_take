import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// One-line filter bar: equal-width segments in a pill, so every option
/// fits on screen without scrolling. Labels shrink to fit if needed.
class SegmentedFilterBar extends StatelessWidget {
  final List<String> filters;
  final String selected;
  final ValueChanged<String> onSelected;
  // Text shown for a filter; defaults to the filter itself.
  final String Function(String filter)? labelFor;
  // Key for each segment is '$keyPrefix-$filter'.
  final String keyPrefix;

  const SegmentedFilterBar({
    super.key,
    required this.filters,
    required this.selected,
    required this.onSelected,
    this.labelFor,
    this.keyPrefix = 'filter',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        children: [
          for (final filter in filters)
            Expanded(
              child: GestureDetector(
                key: Key('$keyPrefix-$filter'),
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(filter),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 36,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color:
                        selected == filter ? AppColors.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(labelFor?.call(filter) ?? filter,
                        maxLines: 1,
                        style: TextStyle(
                            color: selected == filter
                                ? Colors.white
                                : AppColors.inkSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
