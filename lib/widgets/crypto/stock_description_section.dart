// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';
import '../common/expandable_widget.dart';

class StockDescriptionSection extends StatelessWidget {
  final String stockDescription;
  const StockDescriptionSection({super.key, required this.stockDescription});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Padding(
      padding: globalMargin * 4,
      child: Column(
        children: [
          if (stockDescription.length > 271)
            ExpandableWidget(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      stockDescription,
                      style: theme.textTheme.bodyLarge!.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                      overflow: TextOverflow.fade,
                      textAlign: TextAlign.start,
                    ),
                  ),
                ],
              ),
            )
          else
            Row(
              children: [
                Flexible(
                  child: Text(
                    stockDescription,
                    style: theme.textTheme.bodyLarge!.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                    overflow: TextOverflow.fade,
                    textAlign: TextAlign.start,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
