// Dart imports:
import 'dart:core';

// Flutter imports:
import 'package:flutter/material.dart';

class ScrollBackToTopParams {
  final String key;
  final int? index;
  final int? currentIndex;
  final Duration scrollDuration;
  final Curve scrollCurve;

  ScrollBackToTopParams({
    required this.key,
    this.index,
    this.currentIndex,
    this.scrollDuration = const Duration(seconds: 1),
    this.scrollCurve = Curves.easeInOut,
  });
}
