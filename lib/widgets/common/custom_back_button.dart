// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class CustomBackButton extends StatelessWidget {
  final VoidCallback onTap;
  final Widget? icon;
  final Color? iconColor;

  const CustomBackButton({
    super.key,
    required this.onTap,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    // Check platform to determine back button style
    return theme.platform == TargetPlatform.iOS || kIsWeb
        ? IconButton(
            onPressed: onTap,
            icon:
                icon ??
                Icon(
                  Icons.arrow_back_ios,
                  color: iconColor,
                ), // Cupertino-style back arrow
          )
        : IconButton(
            icon:
                icon ??
                Icon(
                  Icons.arrow_back,
                  color: iconColor,
                ), // Material-style back arrow
            onPressed: onTap, // If no onTap provided, fallback to Navigator.pop
          );
  }
}
