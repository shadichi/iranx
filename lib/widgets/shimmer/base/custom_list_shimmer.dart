// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'custom_shimmer.dart';

class CustomListShimmer extends CustomShimmer {
  final Widget listItem;
  final int itemCount;
  final Axis scrollDirection;
  final Widget separator;
  final ScrollPhysics? scrollPhysics;
  final EdgeInsets? padding;

  CustomListShimmer({
    super.key,
    required this.listItem,
    this.itemCount = 4,
    this.scrollDirection = Axis.vertical,
    this.separator = const SizedBox(height: 8),
    this.scrollPhysics,
    this.padding,
  }) : super(
         child: ListView.separated(
           padding: padding,
           shrinkWrap: true,
           scrollDirection: scrollDirection,
           itemBuilder: (context, index) => listItem,
           separatorBuilder: (context, index) => separator,
           itemCount: itemCount,
           physics: scrollPhysics ?? const AlwaysScrollableScrollPhysics(),
         ),
       );
}
