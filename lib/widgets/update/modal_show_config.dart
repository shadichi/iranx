// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/utils/size_controller.dart';
import '../../global_configs.dart';
import '../../models/market.dart';
import '../../res/assets.dart';
import '../../res/common/button_style.dart';
import '../../res/enum/all_config_types.dart';
import '../../res/key/all_controllers_key.dart';
import '../common/expandable_widget.dart';
import '/../controllers/version_controller.dart';
import '/../models/config.dart';

class ModalShowConfig extends StatefulWidget {
  const ModalShowConfig({super.key});

  @override
  State<ModalShowConfig> createState() => _ModalShowConfigState();
}

class _ModalShowConfigState extends State<ModalShowConfig> {
  VersionController versionController = Get.find(
    tag: AllControllersKey.versionControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var width = SizeController().getWidthOfScreen(context);
    var theme = Theme.of(context);

    Config? config = versionController.config;

    Market? installedMarket = availableMarkets.firstWhereOrNull(
      (market) =>
          market.marketName ==
          versionController.configController.appVersion?.market.marketName,
    );

    return Padding(
      padding: globalMargin * 5,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Center(
              child: SvgPicture.asset(
                Get.find<AssetsController>(
                  tag: AllControllersKey.assetsControllerKey,
                ).getAsset(Assets.of(context).images.svgs.update_svg),
              ),
            ),
            const SizedBox(height: 36),
            Center(
              child: RichText(
                text: TextSpan(
                  text:
                      versionController.configType ==
                          ConfigTypes.updateAvailable
                      ? 'new_version'.tr
                      : 'app'.tr,
                  style: theme.textTheme.titleMedium,
                  children: [
                    TextSpan(
                      text: 'iran_exchange'.tr,
                      style: theme.textTheme.titleMedium!.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    TextSpan(
                      text:
                          versionController.configType ==
                              ConfigTypes.updateAvailable
                          ? 'released'.tr
                          : 'update_available'.tr,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (versionController.config != null)
              if (versionController.configType == ConfigTypes.preMashe &&
                  config!.preMasheNotes.isNotEmpty)
                Column(
                  children: [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: config.preMasheNotes.length,
                      itemBuilder: (context, index) {
                        return Text(
                          "• ${config.preMasheNotes[index]}",
                          style: theme.textTheme.bodyMedium!,
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
            if (versionController.config != null)
              if ((versionController.configType == ConfigTypes.preMashe ||
                      versionController.configType ==
                          ConfigTypes.updateAvailable) &&
                  config!.releaseNotes.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'new_version_changes'.tr,
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    ExpandableWidget(
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return Text(
                            "• ${config.releaseNotes[index]}",
                            style: theme.textTheme.bodyMedium,
                          );
                        },
                        separatorBuilder: (context, index) {
                          return const SizedBox(height: 0);
                        },
                        itemCount: config.releaseNotes.length,
                      ),
                    ),
                    const SizedBox(height: 36),
                  ],
                ),
            // check if the installed version is not from any market
            if (installedMarket != null) ...[
              SizedBox(
                width: width,
                child: FilledButton(
                  onPressed: () async {
                    // launch target market
                    await versionController.configController.launchMarket();
                  },
                  style: buttonStyle,
                  child: Text(
                    'update'.tr,
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            SizedBox(
              width: width,
              height: 48,
              child: InkWell(
                splashColor: theme.colorScheme.primary.withValues(alpha: 0.05),
                highlightColor: theme.colorScheme.primary.withValues(
                  alpha: 0.05,
                ),
                onTap: () => AppNavigator.pop(),
                child: Center(
                  child: Text(
                    'remind_me_later'.tr,
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }
}
