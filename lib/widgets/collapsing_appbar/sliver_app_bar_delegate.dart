// Flutter imports:
import 'package:flutter/material.dart';

/* * it is used to create a custom persistent header for a CustomScrollView
 or NestedScrollView that contain a TabBar * */
class SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar? tabBar;
  final Widget? child;
  final Color? color;
  final EdgeInsets? padding;

  SliverAppBarDelegate({this.tabBar, this.child, this.color, this.padding});

  @override
  double get minExtent => tabBar?.preferredSize.height ?? 45;

  @override
  double get maxExtent => tabBar?.preferredSize.height ?? 45;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return tabBar == null
        ? child ?? const SizedBox.shrink()
        : Container(
            color: color,
            padding: padding ?? EdgeInsets.zero,
            child: tabBar,
          );
  }

  @override
  bool shouldRebuild(SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
