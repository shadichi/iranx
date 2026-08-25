// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'custom_shimmer.dart';

class CustomItemShimmer extends CustomShimmer {
  final Widget item;

  const CustomItemShimmer({super.key, required this.item}) : super(child: item);
}
