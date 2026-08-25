// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../res/assets.dart';
import '../../res/iconsax.dart';
import '../../res/key/all_controllers_key.dart';

class NoResultFoundSection extends StatefulWidget {
  final Function onResearchTap;

  const NoResultFoundSection({super.key, required this.onResearchTap});

  @override
  State<NoResultFoundSection> createState() => _NoResultFoundSectionState();
}

class _NoResultFoundSectionState extends State<NoResultFoundSection> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return SingleChildScrollView(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(height: 70),
            SvgPicture.asset(
              Get.find<AssetsController>(
                tag: AllControllersKey.assetsControllerKey,
              ).getAsset(Assets.of(context).images.svgs.not_found_svg),
            ),
            const SizedBox(height: 30),
            Text(
              'no_result_found'.tr,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 15),
            FilledButton.tonalIcon(
              onPressed: () => widget.onResearchTap(),
              icon: const Icon(Iconsax.refresh_linear),
              label: Text('try_again'.tr, style: theme.textTheme.labelLarge),
            ),
          ],
        ),
      ),
    );
  }
}
