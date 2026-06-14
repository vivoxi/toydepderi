import 'package:flutter/material.dart';
import 'package:toy_depderi/core/theme/app_colors.dart';
import 'package:toy_depderi/core/widgets/pressable_scale.dart';

class HspSegmented<T> extends StatelessWidget {
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onChanged;

  /// When true the widget shrinks to its intrinsic width instead of filling
  /// the available space. Use this when HspSegmented sits beside other widgets
  /// inside a Row (e.g. next to a TextFormField) to avoid stealing all width.
  final bool intrinsic;

  const HspSegmented({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.intrinsic = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: intrinsic ? MainAxisSize.min : MainAxisSize.max,
        children: options.map((opt) {
          final isActive = opt.$1 == value;
          final pill = PressableScale(
            onTap: () => onChanged(opt.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              decoration: BoxDecoration(
                color: isActive ? AppColors.dark : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      opt.$2,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isActive ? Colors.white : AppColors.text2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
          return intrinsic ? pill : Expanded(child: pill);
        }).toList(),
      ),
    );
  }
}
