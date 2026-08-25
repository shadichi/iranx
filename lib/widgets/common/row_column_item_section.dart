// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/utils/text_controller.dart';
import '../../res/iconsax.dart';

///This widget is row by default but can be both column and expansion tile if needed as well

class RowColumnItemSection extends StatefulWidget {
  final String title;
  final Widget value;
  final bool needDivider;
  final bool needColumn;
  final bool needExpansionTile;
  final bool needCopy;
  final String contentToCopy;
  final List<Widget>? expandedTileChildren;

  // Optional tooltip button
  final VoidCallback? onToolTipTap;

  const RowColumnItemSection({
    super.key,
    required this.title,
    required this.value,
    this.needDivider = true,
    this.needColumn = false,
    this.needExpansionTile = false,
    this.needCopy = false,
    this.contentToCopy = '',
    this.expandedTileChildren,
    this.onToolTipTap,
  });

  @override
  State<RowColumnItemSection> createState() => _RowColumnItemSectionState();
}

class _RowColumnItemSectionState extends State<RowColumnItemSection> {
  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return InkWell(
      onTap: widget.needCopy
          ? () {
              TextsController().copyTextToClipboard(
                widget.contentToCopy.toEnglishDigit(),
                context: context,
              );
            }
          : null,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.needColumn) ...[
            InkWell(
              onTap: widget.onToolTipTap,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              child: Row(
                children: [
                  Text(
                    widget.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.outline,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (widget.onToolTipTap != null) ...[
                    const SizedBox(width: 6),
                    Icon(
                      size: 16,
                      Iconsax.info_circle_linear,
                      color: theme.colorScheme.outline,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                Expanded(child: widget.value),
                if (widget.needCopy) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Iconsax.copy_linear,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                ],
              ],
            ),
          ] else if (widget.needExpansionTile) ...[
            ListTileTheme(
              data: const ListTileThemeData(
                minTileHeight: 0,
                minVerticalPadding: 0,
              ),
              child: ExpansionTile(
                title: Row(
                  children: [
                    Text(
                      widget.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.outline,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      isExpanded
                          ? Iconsax.arrow_up_2_linear
                          : Iconsax.arrow_down_1_linear,
                      color: theme.colorScheme.outline,
                      size: 16,
                    ),
                    if (widget.onToolTipTap != null) ...[
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: widget.onToolTipTap,
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        child: Icon(
                          size: 16,
                          Iconsax.info_circle_linear,
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  ],
                ),
                showTrailingIcon: true,
                childrenPadding: EdgeInsets.zero,
                tilePadding: EdgeInsets.zero,
                dense: true,
                visualDensity: VisualDensity.compact,
                onExpansionChanged: (value) => {
                  setState(() {
                    isExpanded = value;
                  }),
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [widget.value],
                ),
                children: widget.expandedTileChildren ?? [],
              ),
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: widget.onToolTipTap,
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.outline,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      if (widget.onToolTipTap != null) ...[
                        const SizedBox(width: 6),
                        Icon(
                          size: 16,
                          Iconsax.info_circle_linear,
                          color: theme.colorScheme.outline,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Flexible(child: widget.value),
                      if (widget.needCopy) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Iconsax.copy_linear,
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (widget.needDivider) ...[
            const SizedBox(height: 16),
            Divider(
              color: theme.colorScheme.secondaryContainer.withValues(
                alpha: 0.5,
              ),
              height: 1,
            ),
          ],
        ],
      ),
    );
  }
}
