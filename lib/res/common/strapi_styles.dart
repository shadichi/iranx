// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:html/dom.dart' as dom;

Map<String, String>? strapiStyles({
  required dom.Element element,
  required ThemeData theme,
  Map<String, String>? additionalStyle,
}) {
  if (element.classes.isNotEmpty) {
    String key = element.classes.elementAt(element.classes.length - 1);

    Map<String, Map<String, String>> styles = {
      'paragraph__terms-notices': {
        'margin-top': '16px',
        'border-top-left-radius': '8px',
        'border-top-right-radius': '8px',
        'border-bottom-left-radius': '8px',
        'border-bottom-right-radius': '8px',
        'background-color': colorToHexWithAlpha(
          color: theme.colorScheme.secondaryContainer,
        ),
        'padding-top': '14px',
        'padding-bottom': '14px',
        'padding-left': '16px',
        'padding-right': '16px',
        'font-size': '12px',
        'line-height': '20px',
        'color': colorToHexWithAlpha(color: theme.colorScheme.onSurface),
      },
      'paragraph__terms-description': {
        'font-size': '12px',
        'line-height': '20px',
        'color': colorToHexWithAlpha(color: theme.colorScheme.onSurface),
      },
      'heading-3__terms-title': {
        'margin-top': '16px',
        'font-size': '12px',
        'font-weight': '700',
        'line-height': '20px',
        'color': colorToHexWithAlpha(color: theme.colorScheme.primary),
      },
      'paragraph2': {'font-size': '12px', 'line-height': '16px'},
      'paragraph1': {'font-size': '14px'},
      'heading-6': {'font-size': '12px', 'line-height': '16px'},
      'heading-5': {'font-size': '14px'},
      'heading-4': {'font-size': '16px'},
      'heading-3': {'font-size': '22px', 'line-height': '28px'},
      'heading-2': {'font-size': '24px'},
      'heading-1': {'font-size': '32px', 'line-height': '40px'},
    };

    final headingRegex = RegExp(r'^heading-[1-6]$');
    if (headingRegex.hasMatch(key)) {
      styles[key]?.addEntries(
        {
          'margin-top': '28px',
          'margin-bottom': '16px',
          'font-weight': '400',
        }.entries,
      );
    }

    if (additionalStyle != null) {
      styles[key]?.addEntries(additionalStyle.entries);
    }

    styles[key]?.addEntries({'font-family': 'Estedad'}.entries);

    return styles[key];
  } else {
    return null;
  }
}

String colorToHexWithAlpha({required Color color}) {
  final alpha = (color.a * 255.0).round().clamp(0, 255);
  final red = (color.r * 255.0).round().clamp(0, 255);
  final green = (color.g * 255.0).round().clamp(0, 255);
  final blue = (color.b * 255.0).round().clamp(0, 255);

  return '#${alpha.toRadixString(16).padLeft(2, '0')}'
      '${red.toRadixString(16).padLeft(2, '0')}'
      '${green.toRadixString(16).padLeft(2, '0')}'
      '${blue.toRadixString(16).padLeft(2, '0')}';
}
