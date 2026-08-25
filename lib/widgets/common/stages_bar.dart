// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../global_configs.dart';

class StagesBar extends StatelessWidget {
  const StagesBar({
    super.key,
    required this.totalSteps,
    required this.currentStep,
    this.isSlider = false,
  });
  final int totalSteps;
  final int currentStep;
  final bool isSlider;
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return SizedBox(
      width: 70,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int i = 0; i < totalSteps; i++)
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(2),
                padding: EdgeInsets.zero,
                //width: 17,
                decoration: BoxDecoration(
                  borderRadius: globalBorderRadius,
                  border: Border.all(
                    width: 1,
                    color: (isSlider ? i == currentStep : i < currentStep)
                        ? theme.colorScheme.primary
                        : theme.colorScheme.secondaryContainer,
                  ),
                ),
                child: Divider(
                  height: 5,
                  thickness: 5,
                  color: (isSlider ? i == currentStep : i < currentStep)
                      ? theme.colorScheme.primary
                      : theme.colorScheme.secondaryContainer,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
