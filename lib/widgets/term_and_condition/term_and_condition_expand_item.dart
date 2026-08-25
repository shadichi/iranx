// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

// Project imports:
import '../../global_configs.dart';
import '../../res/common/strapi_styles.dart';
import '../shimmer/html_widget_content_shimmer.dart';

class TermAndConditionExpandItem extends StatelessWidget {
  final String terms;

  const TermAndConditionExpandItem({super.key, required this.terms});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Padding(
      padding: globalMargin * 6,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(color: theme.colorScheme.primaryContainer, height: 1),
          const SizedBox(height: 24),
          HtmlWidget(
            terms,
            customStylesBuilder: (element) {
              return strapiStyles(element: element, theme: theme);
            },
            onLoadingBuilder: (context, element, loadingProgress) =>
                const HtmlWidgetContentShimmer(),
          ),
          const SizedBox(height: 82),
        ],
      ),
    );
  }
}
