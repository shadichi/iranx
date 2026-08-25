// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../custom_status_section.dart';
import '/../global_configs.dart';
import '/../models/status.dart';
import '/../res/enum/status_types.dart';
import '/../res/iconsax.dart';

/// Use this widget JUST inside of [CustomRadioGroup] Widget to handle onChanged and groupValue
class CustomRadioButton<T> extends StatefulWidget {
  final T value;
  final String label;
  final bool enabled;
  final TextStyle? textStyle;
  final List<Widget>? radioChild;

  // Optional tooltip button
  final VoidCallback? onToolTipTap;

  const CustomRadioButton({
    super.key,
    required this.label,
    required this.value,
    this.enabled = true,
    this.textStyle,
    this.onToolTipTap,
    this.radioChild,
  });

  @override
  State<CustomRadioButton<T>> createState() => _CustomRadioButtonState<T>();
}

class _CustomRadioButtonState<T> extends State<CustomRadioButton<T>> {
  Widget get buildRadioSection {
    ThemeData theme = Theme.of(context);

    return Row(
      children: [
        Row(
          children: [
            Radio<T>(
              value: widget.value,
              enabled: widget.enabled,
              visualDensity: VisualDensity.compact,
            ),
            Text(
              widget.label,
              style: widget.textStyle ?? theme.textTheme.bodyMedium,
            ),

            // Show deActive status if enabled is false
            if (!widget.enabled) ...[
              const SizedBox(width: 8),
              const CustomStatusSection(
                status: Status(
                  status: StatusFlags.deactivated,
                  type: StatusType.info,
                ),
              ),
            ],
          ],
        ),
        if (widget.onToolTipTap != null)
          IconButton(
            onPressed: widget.onToolTipTap,
            icon: const Icon(size: 16, Iconsax.info_circle_linear),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return InkWell(
      borderRadius: globalBorderRadius,
      onTap: !widget.enabled
          ? null
          : () {
              RadioGroupRegistry<T>? radioGroup = RadioGroup.maybeOf<T>(
                context,
              );
              if (radioGroup != null) {
                // Check if this value is already selected
                if (radioGroup.groupValue != widget.value) {
                  // Call onChanged with the new value
                  radioGroup.onChanged(widget.value);
                }
              }
            },
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      focusColor: Colors.transparent,
      child: Opacity(
        opacity: widget.enabled ? 1 : 0.5,
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius,
                border: Border.all(color: theme.colorScheme.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  // Radio button section
                  buildRadioSection,

                  // Show radio child if it is not null
                  AnimatedSize(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: ClipRect(
                      child: widget.radioChild == null
                          ? const SizedBox.shrink()
                          : ListView(
                              shrinkWrap: true,
                              padding: globalMargin * 3,
                              physics: const NeverScrollableScrollPhysics(),
                              children: [...widget.radioChild!],
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
