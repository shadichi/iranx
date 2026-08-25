// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/assets_controller.dart';
import '../../../controllers/routes/app_navigator.dart';
import '../../../res/key/all_controllers_key.dart';
import '/../global_configs.dart';
import '/../res/assets.dart';
import '/../res/common/button_style.dart';

class MemoTagModal extends StatefulWidget {
  final String cryptoName;
  const MemoTagModal({super.key, required this.cryptoName});

  @override
  State<MemoTagModal> createState() => _MemoTagModalState();
}

class _MemoTagModalState extends State<MemoTagModal> {
  bool value = false;
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: globalMargin * 4,
      children: [
        SvgPicture.asset(
          Get.find<AssetsController>(
            tag: AllControllersKey.assetsControllerKey,
          ).getAsset(Assets.of(context).images.svgs.danger_svg),
          width: 32,
          height: 32,
        ),
        const SizedBox(height: 16),
        Text(
          'crypto_has_memo_tag'.trParams({'name': widget.cryptoName}),
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: Checkbox(
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                value: value,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                onChanged: (_) {
                  setState(() {
                    value = !value;
                  });
                },
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: InkWell(
                highlightColor: Colors.transparent,
                splashColor: Colors.transparent,
                onTap: () {
                  setState(() {
                    value = !value;
                  });
                },
                child: Text(
                  'understand_memo_tag_necessity'.tr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        FilledButton(
          onPressed: value
              ? () {
                  AppNavigator.pop();
                }
              : null,
          style: buttonStyle,
          child: Text(
            'accept_and_continue'.tr,
            style: theme.textTheme.labelLarge?.copyWith(
              color: value
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.outline,
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
