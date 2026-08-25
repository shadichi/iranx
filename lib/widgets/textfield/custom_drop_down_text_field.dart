// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';
import '/../res/iconsax.dart';

class CustomDropdownTextField<T> extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String)? errorText;
  final Widget? leadingIcon;
  final InputDecorationTheme? inputDecorationTheme;
  final FocusNode? focusNode;
  final String? hintText;
  final bool requestFocusOnTap;
  final bool enableFilter;
  final Widget? label;
  final double? width;
  final Widget? trailingIcon;
  final Widget? selectedTrailingIcon;
  final TextStyle? textStyle;
  final TextAlign textAlign;
  final double menuHeight;
  final Function(T?)? onSelected;
  final List<DropdownMenuEntry<T>>? dropdownMenuEntries;
  final MenuStyle? menuStyle;
  final bool enabled;
  final EdgeInsets padding;

  const CustomDropdownTextField({
    super.key,
    required this.controller,
    this.errorText,
    this.leadingIcon,
    this.inputDecorationTheme,
    this.focusNode,
    this.hintText,
    this.requestFocusOnTap = true,
    this.enableFilter = true,
    this.label,
    this.width,
    this.trailingIcon,
    this.selectedTrailingIcon,
    this.textStyle,
    this.textAlign = TextAlign.start,
    this.menuHeight = 224.0,
    this.onSelected,
    this.dropdownMenuEntries,
    this.menuStyle,
    this.enabled = true, // Default enabled to true
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Padding(
      padding: padding,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.4, // Set opacity based on enabled state
        child: IgnorePointer(
          ignoring: !enabled, // Disable interactions if not enabled
          child: DropdownMenu<T>(
            controller: controller,
            errorText: errorText != null ? errorText!(controller.text) : null,
            leadingIcon: leadingIcon,
            inputDecorationTheme:
                inputDecorationTheme ??
                InputDecorationTheme(
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: globalBorderRadius,
                    borderSide: BorderSide(color: theme.colorScheme.error),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: globalBorderRadius,
                    borderSide: BorderSide(color: theme.colorScheme.outline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: globalBorderRadius,
                    borderSide: BorderSide(color: theme.colorScheme.primary),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: globalBorderRadius,
                    borderSide: BorderSide(color: theme.colorScheme.error),
                  ),
                  disabledBorder: OutlineInputBorder(
                    borderRadius: globalBorderRadius,
                    borderSide: BorderSide(color: theme.colorScheme.outline),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: globalBorderRadius,
                    borderSide: BorderSide(color: theme.colorScheme.outline),
                  ),
                ),
            focusNode: focusNode,
            hintText: hintText,
            requestFocusOnTap: requestFocusOnTap,
            enableFilter: enableFilter,
            label: label,
            width: width,
            trailingIcon:
                trailingIcon ??
                Icon(
                  Iconsax.arrow_down_1_linear,
                  color: focusNode != null && focusNode!.hasFocus
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                ),
            selectedTrailingIcon:
                selectedTrailingIcon ??
                Icon(
                  Iconsax.arrow_up_2_linear,
                  color: focusNode != null && focusNode!.hasFocus
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                ),
            textStyle: textStyle,
            textAlign: textAlign,
            menuHeight: menuHeight,
            onSelected: onSelected,
            dropdownMenuEntries: dropdownMenuEntries ?? [],
            searchCallback: (List<DropdownMenuEntry<T>> entries, String query) {
              return null;
            },
            menuStyle: menuStyle,
          ),
        ),
      ),
    );
  }
}
