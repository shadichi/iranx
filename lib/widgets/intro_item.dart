// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../controllers/utils/size_controller.dart';
import '../global_configs.dart';

class IntroItem extends StatelessWidget {
  final Widget logo;
  final String title;
  final String description;

  const IntroItem({
    super.key,
    required this.logo,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);
    var height = SizeController().getHeightOfScreen(context);

    // Base dimensions for iPhone SE (baseline)
    const double seScreenWidth = 375; // iPhone SE screen width
    const double seScreenHeight = 667; // iPhone SE screen height

    // Calculate scaling factors based on the current device's screen size
    double widthScaleFactor = width / seScreenWidth;
    double heightScaleFactor = height / seScreenHeight;

    return Padding(
      padding: globalMargin * 5,
      child: ListView(
        shrinkWrap: true,
        children: [
          SizedBox(height: 56 * heightScaleFactor), // Scaled height for spacing
          SizedBox(
            height: 200 * heightScaleFactor, // Scaled height for logo container
            width: 272 * widthScaleFactor, // Scaled width for logo container
            child: Center(child: logo), // Center the logo inside the container
          ),
          SizedBox(height: 40 * heightScaleFactor), // Scaled height for spacing
          Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            softWrap: true,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontSize: 20 * widthScaleFactor, // Scaled font size for title
              height: 1.8, // Line height remains constant
            ),
          ),
          SizedBox(height: 8 * heightScaleFactor), // Scaled height for spacing
          Text(
            description,
            textAlign: TextAlign.center,
            maxLines: 2,
            softWrap: true,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize:
                  16 * widthScaleFactor, // Scaled font size for description
            ),
          ),
          SizedBox(height: 48 * heightScaleFactor), // Scaled height for spacing
        ],
      ),
    );
  }
}
