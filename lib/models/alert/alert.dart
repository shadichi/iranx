// Flutter imports:
import 'package:flutter/material.dart';

class Alert {
  final Color? bgColor;
  final Color? borderColor;
  final Color? buttonBackground;
  final Color? buttonTextColor;
  final Color? textColor;
  final IconData? icon;

  Alert({
    required this.buttonTextColor,
    required this.textColor,
    required this.bgColor,
    required this.borderColor,
    required this.buttonBackground,
    required this.icon,
  });
}
