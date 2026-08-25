// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../res/iconsax.dart';

class ExpandableWidget extends StatefulWidget {
  const ExpandableWidget({required this.child, super.key});

  final Widget child;

  @override
  State<ExpandableWidget> createState() => _ExpandableWidgetState();
}

class _ExpandableWidgetState extends State<ExpandableWidget>
    with TickerProviderStateMixin<ExpandableWidget> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Column(
      children: <Widget>[
        AnimatedSize(
          duration: const Duration(milliseconds: 400),
          alignment: Alignment.topCenter,
          curve: Curves.easeInOut,
          child: ConstrainedBox(
            constraints: isExpanded
                ? const BoxConstraints()
                : const BoxConstraints(maxHeight: 150.0),
            child: InkWell(
              onTap: () {
                setState(() => isExpanded = !isExpanded);
              },
              splashColor: Colors.transparent,
              child: widget.child,
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: TextButton(
            style: ButtonStyle(
              overlayColor: WidgetStateProperty.all<Color>(Colors.transparent),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Iconsax.arrow_up_2_linear,
                  size: 16,
                  color: theme.colorScheme.outline,
                ),
                const SizedBox(width: 2),
                Text(
                  'close'.tr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ),
            onPressed: () => setState(() => isExpanded = false),
          ),
          secondChild: TextButton(
            style: ButtonStyle(
              overlayColor: WidgetStateProperty.all<Color>(Colors.transparent),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Iconsax.arrow_down_1_linear,
                  size: 16,
                  color: theme.colorScheme.outline,
                ),
                const SizedBox(width: 2),
                Text(
                  'more'.tr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ),
            onPressed: () => setState(() => isExpanded = true),
          ),
          crossFadeState: isExpanded
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          duration: const Duration(milliseconds: 400),
        ),
      ],
    );
  }
}
