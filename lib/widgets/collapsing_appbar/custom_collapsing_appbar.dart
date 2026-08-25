// Flutter imports:
import 'package:flutter/material.dart';

/* * CustomCollapsingAppBar widget designed to create a collapsing app bar that can be used within a CustomScrollView or NestedScrollView
* child widget you provide will be displayed within the flexible space of the app bar.
* */
class CustomCollapsingAppBar extends StatelessWidget {
  final double expandedHeight;
  final Widget child;
  final Widget? bottomWidget;

  const CustomCollapsingAppBar({
    super.key,
    required this.expandedHeight,
    required this.child,
    this.bottomWidget,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: false,
      expandedHeight: expandedHeight,
      toolbarHeight: 0,
      flexibleSpace: FlexibleSpaceBar(background: child),
      bottom: bottomWidget != null
          ? PreferredSize(
              preferredSize: const Size.fromHeight(4),
              child: bottomWidget!,
            )
          : null,
    );
  }
}
