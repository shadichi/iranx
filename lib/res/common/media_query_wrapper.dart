// Flutter imports:
import 'package:flutter/material.dart';

/// A wrapper widget that ensures a consistent text scaling factor across the app.
///
/// This widget clamps the text scaling factor to a specified range, ensuring
/// that the font size remains independent of the device's text size settings.
/// This can be useful for maintaining a consistent design and user experience.
class MediaQueryWrapper extends StatelessWidget {
  final Widget child;

  /// Creates a MediaQueryWrapper.
  ///
  /// The [child] parameter is the widget that will be wrapped with the adjusted
  /// [MediaQuery] settings.
  const MediaQueryWrapper({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    // Create a new MediaQueryData with the updated text scaling factor.
    // This will override the existing text scaling factor in the MediaQuery.
    // This ensures that text within this subtree is scaled according to the calculated scale factor.

    // Retrieve the MediaQueryData from the current context.
    final mediaQueryData = MediaQuery.of(context);

    // Calculate the scaled text factor using the clamp function to ensure it stays within a specified range.
    final scale = mediaQueryData.textScaler.clamp(
      minScaleFactor: 1.0, // Minimum scale factor allowed.
      maxScaleFactor: 1.0, // Maximum scale factor allowed.
    );

    return MediaQuery(
      // Copy the original MediaQueryData and replace the textScaler with the calculated scale.
      data: mediaQueryData.copyWith(textScaler: scale),
      // Pass the original child widget to maintain the widget hierarchy.
      child: child,
    );
  }
}
