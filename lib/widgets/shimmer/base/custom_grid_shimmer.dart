// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'custom_shimmer.dart';

class CustomGridShimmer extends CustomShimmer {
  final int itemCount;
  final Widget item;
  final double crossAxisSpacing;
  final double mainAxisSpacing;
  final double? childAspectRatio;

  CustomGridShimmer({
    super.key,
    required this.item,
    required this.itemCount,
    required this.crossAxisSpacing,
    required this.mainAxisSpacing,
    this.childAspectRatio,
  }) : super(
         child: GridView.builder(
           shrinkWrap: true,
           scrollDirection: Axis.vertical,
           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
             crossAxisCount: 2,
             mainAxisSpacing: mainAxisSpacing,
             crossAxisSpacing: crossAxisSpacing,
             childAspectRatio: childAspectRatio ?? 1,
           ),
           itemCount: itemCount,
           itemBuilder: (context, index) {
             return item;
           },
         ),
       );
}
