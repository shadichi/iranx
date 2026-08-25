// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';

// Project imports:
import '../controllers/config_controller.dart';
import '../controllers/utils/size_controller.dart';
import '../global_configs.dart';
import '/../res/key/all_controllers_key.dart';
import 'change_configuration_modal.dart';
import 'common/custom_modal_bottom_sheet.dart';

class AppVersionItem extends StatelessWidget {
  AppVersionItem({super.key});

  final ConfigController configController = Get.find(
    tag: AllControllersKey.configControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        width: width,
        height: 56,
        padding: globalMarginAll * 3,
        alignment: Alignment.center,
        decoration: BoxDecoration(borderRadius: globalBorderRadius * 2),
        child: SecretKnockDetector(
          knockPattern: SecretPatterns.accessible,
          onSecretKnock: () {
            const CustomModalBottomSheet(
              needAnimation: false,
              bottomSheetModal: ChangeConfigurationModal(),
            ).openBottomSheet(context: context);
          }, // Disables the knock detector when not in debug or profile mode
          child: Center(
            child: Text(
              (configController.appVersion?.version == null ||
                      configController.appVersion?.market.marketSlug.name ==
                          null)
                  ? ""
                  : "${configController.appVersion?.version}-${configController.appVersion?.market.marketSlug.name}",
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.outline,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
