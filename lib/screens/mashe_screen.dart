// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../controllers/assets_controller.dart';
import '../res/assets.dart';
import '../res/common/button_style.dart';
import '../widgets/common/bottom_appbar_section.dart';
import '/../controllers/version_controller.dart';
import '/../global_configs.dart';
import '/../models/config.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_scaffold.dart';

class MasheScreen extends StatelessWidget {
  const MasheScreen({super.key});

  @override
  Widget build(BuildContext context) {
    VersionController versionController = Get.find(
      tag: AllControllersKey.versionControllerKey,
    );

    Config? config = versionController.config;
    var theme = Theme.of(context);

    return CustomScaffold(
      appBar: AppBar(
        title: Text('update'.tr, style: theme.textTheme.titleMedium),
        bottom: const BottomAppBarSection(isDivider: true),
      ),
      bottomSheet: FilledButton(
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
      bodyBuilder: (context) {
        return Padding(
          padding: globalMargin * 6,
          child: ListView(
            shrinkWrap: true,
            children: [
              const SizedBox(height: 36),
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
                    text: 'app'.tr,
                    style: theme.textTheme.titleMedium,
                    children: [
                      TextSpan(
                        text: 'iran_exchange'.tr,
                        style: theme.textTheme.titleMedium!.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      TextSpan(
                        text: 'update_available'.tr,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (config != null)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: config.forceNotes.length,
                  itemBuilder: (context, index) {
                    return Text(
                      "• ${config.forceNotes[index]}",
                      style: theme.textTheme.bodyMedium,
                    );
                  },
                ),
              const SizedBox(height: 20),
              Text('new_version_changes'.tr, style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              if (config != null)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: config.releaseNotes.length,
                  itemBuilder: (context, index) {
                    return Text(
                      "• ${config.releaseNotes[index]}",
                      style: theme.textTheme.bodyMedium,
                    );
                  },
                ),
              const SizedBox(height: 100),
            ],
          ),
        );
      },
    );
  }
}
