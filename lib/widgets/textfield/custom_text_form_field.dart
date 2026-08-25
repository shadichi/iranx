// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Project imports:
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';

class CustomTextFormField extends StatefulWidget {
  final String? labelText;
  final TextInputType? keyboardType;
  final TextDirection? textDirection;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final int? maxLength;
  final int? minLine;
  final String? Function(String?)? validator;
  final int? maxLines;
  final ValueChanged<String>? onChanged;
  final EdgeInsets? scrollPadding;
  final VoidCallback? onTap;
  final bool enabled;
  final bool readOnly;
  final Widget? suffixIcon;
  final BoxConstraints? suffixIconConstraints;
  final Widget? prefixIcon;
  final BoxConstraints? prefixIconConstraints;
  final BuildContext parentContext;
  final String initialValue;
  final FloatingLabelBehavior? floatingLabelBehavior;
  final List<TextInputFormatter>? inputFormatters;
  final String? errorText;
  final bool? autoFocus;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final TextEditingController? controller;
  final Function(String)? onSubmit;
  final AutovalidateMode? autoValidateMode;

  // Use these 2 variable to handle text validation
  // in text fields that use convert digits by locale
  final bool needSeRagham;
  final bool needFormatTextFieldNumber;

  const CustomTextFormField({
    super.key,
    this.labelText,
    this.controller,
    this.keyboardType,
    this.textDirection,
    this.textInputAction,
    this.obscureText = false,
    this.maxLength,
    this.minLine,
    this.maxLines = 1,
    this.onChanged,
    this.onTap,
    this.enabled = true,
    this.readOnly = false,
    this.suffixIcon,
    this.suffixIconConstraints,
    required this.parentContext,
    this.initialValue = '',
    this.floatingLabelBehavior,
    this.inputFormatters,
    this.errorText,
    this.autoFocus,
    this.focusNode,
    this.nextFocus,
    this.validator,
    this.prefixIcon,
    this.prefixIconConstraints,
    this.scrollPadding,
    this.onSubmit,
    this.autoValidateMode,
    this.needSeRagham = false,
    this.needFormatTextFieldNumber = false,
  });

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool hasValue = false;
  bool hasFocus = false;

  @override
  void initState() {
    widget.focusNode?.addListener(_onFocusChange);
    if (widget.initialValue != '') {
      hasValue = true;
    }
    super.initState();
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() {
        hasFocus = widget.focusNode?.hasFocus ?? false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.obscureText,
      textInputAction: widget.textInputAction,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      maxLength: widget.maxLength,
      minLines: widget.minLine,
      maxLines: widget.maxLines,
      readOnly: widget.readOnly,
      focusNode: widget.focusNode,
      validator: widget.validator,
      autofocus: widget.autoFocus ?? false,
      onFieldSubmitted: (v) {
        FocusScope.of(context).requestFocus(widget.nextFocus);
        if (widget.onSubmit != null) {
          widget.onSubmit!(v);
        }
      },
      textDirection: widget.textDirection,
      autovalidateMode: widget.autoValidateMode,
      decoration: InputDecoration(
        counterText: '',
        errorText: widget.errorText,
        enabledBorder: OutlineInputBorder(
          borderRadius: globalBorderRadius,
          borderSide: BorderSide(width: 1.0, color: theme.colorScheme.outline),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: globalBorderRadius,
          borderSide: BorderSide(
            width: 1.0,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: globalBorderRadius,
          borderSide: BorderSide(width: 1.0, color: theme.colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: globalBorderRadius,
          borderSide: BorderSide(width: 1.0, color: theme.colorScheme.error),
        ),
        labelText: widget.labelText,
        labelStyle: theme.textTheme.bodyLarge!.copyWith(
          color: !widget.enabled
              ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
              : hasFocus
              ? theme.colorScheme.primary
              : hasValue
              ? theme.colorScheme.onSurfaceVariant
              : null,
        ),
        floatingLabelBehavior: widget.floatingLabelBehavior,
        suffixIcon: widget.suffixIcon,
        suffixIconColor: theme.colorScheme.onSurfaceVariant,
        suffixIconConstraints: widget.suffixIconConstraints,
        prefixIcon: widget.prefixIcon,
        prefixIconColor: theme.colorScheme.onSurfaceVariant,
        prefixIconConstraints: widget.prefixIconConstraints,
      ),
      enabled: widget.enabled,
      scrollPadding:
          widget.scrollPadding ??
          EdgeInsets.only(
            bottom: MediaQuery.of(widget.parentContext).viewInsets.bottom,
          ),
      onChanged: (value) {
        // Handle hasValue variable
        value.isEmpty ? hasValue = false : hasValue = true;

        // Handle text format if needed
        if (widget.controller != null && widget.needFormatTextFieldNumber) {
          TextsController().formatTextFieldNumber(
            value: value,
            controller: widget.controller!,
            needSeRagham: widget.needSeRagham,
          );
        }

        // Handle onChanged
        if (widget.onChanged != null) widget.onChanged!(value);

        // Set State to update UI
        setState(() {});
      },
      onTap: widget.onTap,
    );
  }
}
