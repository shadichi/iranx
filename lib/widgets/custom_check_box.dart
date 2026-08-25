// Flutter imports:
import 'package:flutter/material.dart';

class CustomCheckBox extends StatefulWidget {
  //use for title position
  final TextDirection? titlePosition;

  //if need title should use both titlePosition and title
  final String? title;
  final TextStyle? titleStyle;

  final bool checkboxValue;
  final ValueChanged<bool?>? onChanged;

  const CustomCheckBox({
    super.key,
    this.title,
    this.titleStyle,
    this.onChanged,
    this.titlePosition,
    required this.checkboxValue,
  });

  @override
  State<CustomCheckBox> createState() => _CustomCheckBoxState();
}

class _CustomCheckBoxState extends State<CustomCheckBox> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Directionality(
      textDirection: widget.titlePosition ?? TextDirection.rtl,
      child: TextButton(
        onPressed: () {
          widget.onChanged!(!widget.checkboxValue);
        },
        child: Row(
          children: [
            Text(
              widget.title ?? "",
              style:
                  widget.titleStyle ??
                  theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                border: Border.all(
                  width: 1.5,
                  color: widget.checkboxValue
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outlineVariant,
                ),
              ),
              child: Checkbox(
                checkColor: theme.colorScheme.primary,
                fillColor: WidgetStatePropertyAll<Color>(
                  theme.colorScheme.surface,
                ),
                side: BorderSide.none,
                value: widget.checkboxValue,
                onChanged: widget.onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
