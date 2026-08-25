// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

class BottomAppBarSection extends StatefulWidget
    implements PreferredSizeWidget {
  final bool isLoading;
  final bool isDivider;
  final RxBool? rxLoading;

  const BottomAppBarSection({
    super.key,
    this.rxLoading,
    this.isLoading = false,
    this.isDivider = false,
  });

  @override
  final Size preferredSize = const Size.fromHeight(4);

  @override
  State<BottomAppBarSection> createState() => _BottomAppBarSectionState();
}

class _BottomAppBarSectionState extends State<BottomAppBarSection> {
  @override
  Widget build(BuildContext context) {
    var colorScheme = Theme.of(context).colorScheme;

    return PreferredSize(
      preferredSize: widget.preferredSize,
      child: widget.rxLoading != null
          ? Obx(
              () => Column(
                children: [
                  widget.rxLoading!.value || widget.isLoading
                      ? const LinearProgressIndicator()
                      : widget.isDivider
                      ? Divider(
                          color: colorScheme.primary.withValues(alpha: 0.08),
                          height: 1,
                          thickness: 1,
                        )
                      : const SizedBox(height: 4),
                ],
              ),
            )
          : Column(
              children: [
                widget.isLoading
                    ? const LinearProgressIndicator()
                    : widget.isDivider
                    ? Divider(
                        color: colorScheme.primary.withValues(alpha: 0.08),
                        height: 1,
                        thickness: 1,
                      )
                    : const SizedBox(height: 4),
              ],
            ),
    );
  }
}
