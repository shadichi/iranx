// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/utils/size_controller.dart';
import '../../res/assets.dart';
import '../../res/common/button_style.dart';
import '../../res/key/all_controllers_key.dart';
import '../common/expandable_widget.dart';
import '/../controllers/version_controller.dart';
import '/../global_configs.dart';

class AfterUpdateModal extends StatefulWidget {
  final List<String> releaseNotes;
  const AfterUpdateModal({super.key, required this.releaseNotes});

  @override
  State<AfterUpdateModal> createState() => _AfterUpdateModalState();
}

class _AfterUpdateModalState extends State<AfterUpdateModal> {
  VersionController versionController = Get.find(
    tag: AllControllersKey.versionControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var width = SizeController().getWidthOfScreen(context);
    var theme = Theme.of(context);
    return Padding(
      padding: globalMargin * 5,
      child: ListView(
        shrinkWrap: true,
        children: [
          const SizedBox(height: 24),
          Center(
            child: SvgPicture.asset(
              Get.find<AssetsController>(
                tag: AllControllersKey.assetsControllerKey,
              ).getAsset(Assets.of(context).images.svgs.release_note_svg),
            ),
          ),
          const SizedBox(height: 36),
          Center(
            child: RichText(
              text: TextSpan(
                text: '${'last_version'.tr} ',
                style: theme.textTheme.titleMedium,
                children: [
                  TextSpan(
                    text: 'iran_exchange'.tr,
                    style: theme.textTheme.titleMedium!.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  TextSpan(
                    text: ' ${'has_been_installed'.tr}!',
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${'version_changes'.tr}:',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              ExpandableWidget(
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: widget.releaseNotes.length,
                  itemBuilder: (context, index) {
                    return Text(
                      "• ${widget.releaseNotes[index]}",
                      style: theme.textTheme.bodyMedium!,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: width,
            child: FilledButton(
              onPressed: () => AppNavigator.pop(),
              style: buttonStyle.copyWith(
                backgroundColor: WidgetStateProperty.all(
                  theme.colorScheme.secondaryContainer,
                ),
              ),
              child: Text(
                'understand'.tr,
                style: theme.textTheme.labelLarge!.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
