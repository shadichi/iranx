// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';

// Project imports:
import '../../global_configs.dart';
import '/../res/common/button_style.dart';

class CustomNoItemSection extends StatelessWidget {
  final String svg;
  final double svgHeight;
  final String text;
  final String? buttonText;
  final VoidCallback? buttonOnTap;

  const CustomNoItemSection({
    super.key,
    required this.svg,
    this.svgHeight = 100,
    required this.text,
    this.buttonText,
    this.buttonOnTap,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: globalMarginAll * 4,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 30),
            SvgPicture.asset(svg, height: svgHeight),
            const SizedBox(height: 24),
            Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            if (buttonText != null) ...[
              const SizedBox(height: 24),
              FilledButton(
                style: buttonStyle,
                onPressed: buttonOnTap,
                child: Text(buttonText ?? ""),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
