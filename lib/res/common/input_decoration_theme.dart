// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';
import 'color_scheme.dart';

InputDecorationTheme lightInputDecorationTheme = InputDecorationTheme(
  enabledBorder: OutlineInputBorder(
    borderRadius: globalBorderRadius,
    borderSide: BorderSide.none,
  ),
  fillColor: lightColorScheme.primary.withValues(alpha: 0.05),
  focusedBorder: OutlineInputBorder(
    borderRadius: globalBorderRadius,
    borderSide: BorderSide(width: 2.0, color: lightColorScheme.primary),
  ),
);

InputDecorationTheme darkInputDecorationTheme = InputDecorationTheme(
  enabledBorder: OutlineInputBorder(
    borderRadius: globalBorderRadius,
    borderSide: BorderSide.none,
  ),
  fillColor: darkColorScheme.primary.withValues(alpha: 0.05),
  focusedBorder: OutlineInputBorder(
    borderRadius: globalBorderRadius,
    borderSide: BorderSide(width: 2.0, color: darkColorScheme.primary),
  ),
);
