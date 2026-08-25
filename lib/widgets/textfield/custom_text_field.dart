// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Project imports:
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';

class CustomTextField extends StatefulWidget {
  final String? labelText;
  final TextInputType keyboardType;
  final TextDirection? textDirection;
  final TextInputAction? textInputAction;
  final TextAlignVertical? textAlignVertical;
  final bool obscureText;
  final int? maxLength;
  final int? maxLines;
  final int? minLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool enabled;
  final bool readOnly;
  final Widget? suffixIcon;
  final BoxConstraints? suffixIconConstraints;
  final Widget? prefixIcon;
  final BoxConstraints? prefixIconConstraints;
  final BuildContext parentContext;
  final String initialValue;
  final TextEditingController? controller;
  final FloatingLabelBehavior? floatingLabelBehavior;
  final List<TextInputFormatter>? inputFormatters;
  final String? errorText;
  final FocusNode? focusNode;
  final Widget? supporting;
  final EdgeInsets? scrollPadding;
  final ValueChanged<bool>? onFocusChange;
  final TextAlign? textAlign;
  final Color? enableBorderColor;
  final InputDecoration? decoration;
  final String? hintText;
  final BorderRadius? borderRadius;
  final Widget Function(BuildContext, EditableTextState)? contextMenuBuilder;
  final TextStyle? hintStyle;
  final bool? alignLabelWithHint;
  final Color? cursorColor;

  // Use these 2 variable to handle text validation
  // in text fields that use convert digits by locale
  final bool needSeRagham;
  final bool needFormatTextFieldNumber;

  const CustomTextField({
    super.key,
    this.labelText,
    this.keyboardType = TextInputType.text,
    this.textDirection,
    this.textInputAction,
    this.textAlignVertical,
    this.obscureText = false,
    this.maxLength,
    this.maxLines = 1,
    this.minLines = 1,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.enabled = true,
    this.readOnly = false,
    this.suffixIcon,
    this.suffixIconConstraints,
    this.prefixIcon,
    this.prefixIconConstraints,
    required this.parentContext,
    this.initialValue = '',
    this.controller,
    this.floatingLabelBehavior,
    this.inputFormatters,
    this.errorText,
    this.focusNode,
    this.onFocusChange,
    this.textAlign,
    this.supporting,
    this.scrollPadding,
    this.enableBorderColor,
    this.decoration,
    this.hintText,
    this.borderRadius,
    this.contextMenuBuilder,
    this.hintStyle,
    this.alignLabelWithHint,
    this.needSeRagham = false,
    this.needFormatTextFieldNumber = false,
    this.cursorColor,
  });

  @override
  State<CustomTextField> createState() => CustomTextFieldState();
}

class CustomTextFieldState extends State<CustomTextField> {
  TextEditingController controller = TextEditingController();
  late FocusNode focusNode;
  bool hasFocus = false;
  bool hasValue = false;

  @override
  void initState() {
    super.initState();
    focusNode = widget.focusNode ?? FocusNode();
    focusNode.addListener(_onFocusChange);
    if (widget.controller == null) {
      controller = TextEditingController(text: widget.initialValue);
    } else {
      controller = widget.controller!;
    }
    if (widget.initialValue != '') {
      hasValue = true;
    }
  }

  @override
  void dispose() {
    if (widget.focusNode == null) {
      focusNode.removeListener(_onFocusChange);
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  void _onFocusChange() {
    setState(() {
      hasFocus = focusNode.hasFocus;
    });

    // Notify external listener of focus change
    if (widget.onFocusChange != null) {
      widget.onFocusChange!(hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return TextField(
      controller: controller,
      focusNode: focusNode,
      contextMenuBuilder:
          widget.contextMenuBuilder ??
          (context, editableTextState) {
            return AdaptiveTextSelectionToolbar.editableText(
              editableTextState: editableTextState,
            );
          },
      cursorColor: widget.cursorColor,
      readOnly: widget.readOnly,
      textDirection: widget.textDirection,
      textInputAction: widget.textInputAction,
      obscureText: widget.obscureText,
      obscuringCharacter: '*',
      maxLength: widget.maxLength,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      textAlignVertical: widget.textAlignVertical ?? TextAlignVertical.top,
      keyboardType: widget.keyboardType,
      textAlign: widget.textAlign ?? TextAlign.start,
      autocorrect: false,
      inputFormatters: widget.inputFormatters,
      style: !widget.enabled
          ? TextStyle(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.38),
            )
          : null,
      decoration:
          widget.decoration ??
          InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              vertical: kIsWeb ? 20.5 : 16.5,
              horizontal: 16,
            ),
            counterText: '',
            errorText: widget.errorText,
            enabledBorder: OutlineInputBorder(
              borderRadius: widget.borderRadius ?? globalBorderRadius,
              borderSide: BorderSide(
                width: 1.0,
                color: widget.enableBorderColor ?? theme.colorScheme.outline,
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: widget.borderRadius ?? globalBorderRadius,
              borderSide: BorderSide(
                width: 1.0,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: widget.borderRadius ?? globalBorderRadius,
              borderSide: BorderSide(
                width: 1.0,
                color: theme.colorScheme.error,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: widget.borderRadius ?? globalBorderRadius,
              borderSide: BorderSide(
                width: 2.0,
                color: theme.colorScheme.primary,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: widget.borderRadius ?? globalBorderRadius,
              borderSide: BorderSide(
                width: 1.0,
                color: theme.colorScheme.error,
              ),
            ),
            labelText: widget.labelText,
            labelStyle: theme.textTheme.bodyLarge?.copyWith(
              color: !widget.enabled
                  ? theme.colorScheme.onSurface.withValues(alpha: 0.38)
                  : focusNode.hasFocus
                  ? theme.colorScheme.primary
                  : hasValue
                  ? theme.colorScheme.onSurfaceVariant
                  : null,
            ),
            prefixIcon: widget.prefixIcon,
            floatingLabelBehavior: widget.floatingLabelBehavior,
            suffixIcon: widget.suffixIcon,
            suffixIconColor: theme.colorScheme.onSurfaceVariant,
            suffixIconConstraints: widget.suffixIconConstraints,
            prefixIconColor: theme.colorScheme.onSurfaceVariant,
            prefixIconConstraints: widget.prefixIconConstraints,
            helper: widget.supporting,
            hintText: widget.hintText,
            hintStyle: widget.hintStyle,
            alignLabelWithHint: widget.alignLabelWithHint,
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
      onSubmitted: (value) {
        if (widget.onSubmitted != null) {
          widget.onSubmitted!(value);
        }
      },
      onTap: widget.onTap,
    );
  }
}
