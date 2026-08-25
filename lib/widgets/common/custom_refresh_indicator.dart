// Flutter imports:
import 'package:flutter/material.dart';

class CustomRefreshIndicator extends StatefulWidget {
  final Widget child;
  final RefreshCallback onRefresh;
  final Function(ScrollNotification)? notificationPredicate;

  const CustomRefreshIndicator({
    super.key,
    required this.child,
    required this.onRefresh,
    this.notificationPredicate,
  });

  @override
  State<CustomRefreshIndicator> createState() => _CustomRefreshIndicatorState();
}

class _CustomRefreshIndicatorState extends State<CustomRefreshIndicator> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      strokeWidth: 2,
      color: theme.colorScheme.primaryContainer,
      backgroundColor: theme.colorScheme.primary,
      notificationPredicate: widget.notificationPredicate == null
          ? (notification) => true
          : (notification) => widget.notificationPredicate!(notification),
      child: widget.child,
    );
  }
}
