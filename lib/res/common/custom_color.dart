// Flutter imports:
import 'package:flutter/material.dart';

const success = Color(0xFF006C46);
const warning = Color(0xFF006C46);

CustomColors lightCustomColors = const CustomColors(
  sourceSuccess: Color(0xFF006C46),
  success: Color(0xFF006C46),
  onSuccess: Color(0xFFFFFFFF),
  successContainer: Color(0xFF8FF7C0),
  onSuccessContainer: Color(0xFF002112),
  warning: Color(0xFF6F5D00),
  onWarning: Color(0xFFFFFFFF),
  warningContainer: Color(0xFFFFE264),
  onWarningContainer: Color(0xFF221B00),
  secondaryContainerVariant: Color(0xFFDDE1F9),
  redContainer: Color(0xFFFFECEA),
  onRedContainer: Color(0xFFBA1A1A),
  redBorder: Color(0xFFCA4C4C),
  blueContainer: Color(0xFFF2F4FF),
  onBlueContainer: Color(0xFF0E53D9),
  blueBorder: Color(0xFF6C8DFD),
  yellowContainer: Color(0xFFFFE9B8),
  onYellowContainer: Color(0xFF8F6005),
  yellowBorder: Color(0xFFB1893C),
  greenContainer: Color(0xFFEBFBEC),
  onGreenContainer: Color(0xFF009C63),
  greenBorder: Color(0xFF90E1BD),
  greyContainer: Color(0xFFC6C6D0),
  onGreyContainer: Color(0xFF1B1B1F),
  greyBorder: Color(0xFF757680),
);

CustomColors darkCustomColors = const CustomColors(
  sourceSuccess: Color(0xFF006C46),
  success: Color(0xFF72DAA5),
  onSuccess: Color(0xFF003822),
  successContainer: Color(0xFF005234),
  onSuccessContainer: Color(0xFF8FF7C0),
  warning: Color(0xFFE1C64B),
  onWarning: Color(0xFF3A3000),
  warningContainer: Color(0xFF534600),
  onWarningContainer: Color(0xFFFFE264),
  secondaryContainerVariant: Color(0xFF2B3042),
  redContainer: Color(0xFF2E0400),
  onRedContainer: Color(0xFFFFAEB3),
  redBorder: Color(0xFFFF7F7F),
  blueContainer: Color(0xFF0F163B),
  onBlueContainer: Color(0xFF0E53D9),
  blueBorder: Color(0xFF6C8DFD),
  yellowContainer: Color(0xFF3A2800),
  onYellowContainer: Color(0xFFFFD37D),
  yellowBorder: Color(0xFFE4BF79),
  greenContainer: Color(0xFF002002),
  onGreenContainer: Color(0xFF56D6A7),
  greenBorder: Color(0xFF69D8A6),
  greyContainer: Color(0xFF45464F),
  onGreyContainer: Color(0xFFC6C6D0),
  greyBorder: Color(0xFF8F909A),
);

@immutable
class CustomColors extends ThemeExtension<CustomColors> {
  const CustomColors({
    required this.sourceSuccess,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.secondaryContainerVariant,
    required this.redContainer,
    required this.onRedContainer,
    required this.redBorder,
    required this.blueContainer,
    required this.onBlueContainer,
    required this.blueBorder,
    required this.yellowContainer,
    required this.onYellowContainer,
    required this.yellowBorder,
    required this.greenContainer,
    required this.onGreenContainer,
    required this.greenBorder,
    required this.greyContainer,
    required this.onGreyContainer,
    required this.greyBorder,
  });

  final Color? sourceSuccess;
  final Color? success;
  final Color? onSuccess;
  final Color? successContainer;
  final Color? onSuccessContainer;
  final Color? warning;
  final Color? onWarning;
  final Color? warningContainer;
  final Color? onWarningContainer;
  final Color? secondaryContainerVariant;
  final Color? redContainer;
  final Color? onRedContainer;
  final Color? redBorder;
  final Color? blueContainer;
  final Color? onBlueContainer;
  final Color? blueBorder;
  final Color? yellowContainer;
  final Color? onYellowContainer;
  final Color? yellowBorder;
  final Color? greenContainer;
  final Color? onGreenContainer;
  final Color? greenBorder;
  final Color? greyContainer;
  final Color? onGreyContainer;
  final Color? greyBorder;

  @override
  CustomColors copyWith({
    Color? sourceSuccess,
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? secondaryContainerVariant,
    Color? redContainer,
    Color? onRedContainer,
    Color? redBorder,
    Color? blueContainer,
    Color? onBlueContainer,
    Color? blueBorder,
    Color? yellowContainer,
    Color? onYellowContainer,
    Color? yellowBorder,
    Color? greenContainer,
    Color? onGreenContainer,
    Color? greenBorder,
  }) {
    return CustomColors(
      sourceSuccess: sourceSuccess ?? this.sourceSuccess,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      secondaryContainerVariant:
          secondaryContainerVariant ?? this.secondaryContainerVariant,
      redContainer: redContainer ?? this.redContainer,
      onRedContainer: onRedContainer ?? this.onRedContainer,
      redBorder: redBorder ?? this.redBorder,
      blueContainer: blueContainer ?? this.blueContainer,
      onBlueContainer: onBlueContainer ?? this.onBlueContainer,
      blueBorder: blueBorder ?? this.blueBorder,
      yellowContainer: yellowContainer ?? this.yellowContainer,
      onYellowContainer: onYellowContainer ?? this.onYellowContainer,
      yellowBorder: yellowBorder ?? this.yellowBorder,
      greenContainer: greenContainer ?? this.greenContainer,
      onGreenContainer: onGreenContainer ?? this.onGreenContainer,
      greenBorder: greenBorder ?? this.greenBorder,
      greyContainer: greyContainer ?? greyContainer,
      onGreyContainer: onGreyContainer ?? onGreyContainer,
      greyBorder: greyBorder ?? greyBorder,
    );
  }

  @override
  CustomColors lerp(ThemeExtension<CustomColors>? other, double t) {
    if (other is! CustomColors) {
      return this;
    }
    return CustomColors(
      sourceSuccess: Color.lerp(sourceSuccess, other.sourceSuccess, t),
      success: Color.lerp(success, other.success, t),
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t),
      successContainer: Color.lerp(successContainer, other.successContainer, t),
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      ),
      warning: Color.lerp(warning, other.warning, t),
      onWarning: Color.lerp(onWarning, other.onWarning, t),
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t),
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      ),
      secondaryContainerVariant: Color.lerp(
        secondaryContainerVariant,
        other.secondaryContainerVariant,
        t,
      ),
      redContainer: Color.lerp(redContainer, other.redContainer, t),
      onRedContainer: Color.lerp(onRedContainer, other.onRedContainer, t),
      redBorder: Color.lerp(redBorder, other.redBorder, t),
      blueContainer: Color.lerp(blueContainer, other.blueContainer, t),
      onBlueContainer: Color.lerp(onBlueContainer, other.onBlueContainer, t),
      blueBorder: Color.lerp(blueBorder, other.blueBorder, t),
      yellowContainer: Color.lerp(yellowContainer, other.yellowContainer, t),
      onYellowContainer: Color.lerp(
        onYellowContainer,
        other.onYellowContainer,
        t,
      ),
      yellowBorder: Color.lerp(yellowBorder, other.yellowBorder, t),
      greenContainer: Color.lerp(greenContainer, other.greenContainer, t),
      onGreenContainer: Color.lerp(onGreenContainer, other.onGreenContainer, t),
      greenBorder: Color.lerp(greenBorder, other.greenBorder, t),
      greyContainer: Color.lerp(greyContainer, other.greyContainer, t),
      onGreyContainer: Color.lerp(onGreyContainer, other.onGreyContainer, t),
      greyBorder: Color.lerp(greyBorder, other.greyBorder, t),
    );
  }
}
