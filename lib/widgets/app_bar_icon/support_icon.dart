// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../common/custom_badge.dart';
import '../common/custom_modal_bottom_sheet.dart';
import '../support/select_support_modal.dart';
import '/../controllers/profile/support_controller.dart';
import '/../global_configs.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';

class SupportIcon extends StatelessWidget {
  final Color? iconColor;

  const SupportIcon({super.key, this.iconColor});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    SupportController supportController = Get.find(
      tag: AllControllersKey.supportControllerKey,
    );

    return Obx(
      () => CustomBadge(
        badgeNumber: supportController.unreadTicketCount.value.toString(),
        padding: globalMargin,
        topPositionedValue: 3,
        rightPositionedValue: 3,
        child: Row(
          children: [
            InkWell(
              splashColor: theme.colorScheme.outlineVariant.withValues(
                alpha: 0.3,
              ),
              highlightColor: theme.colorScheme.outlineVariant.withValues(
                alpha: 0.3,
              ),
              borderRadius: globalBorderRadius * 2,
              child: SizedBox(
                height: 48,
                width: 48,
                child: Icon(
                  Iconsax.headphone_linear,
                  color: iconColor ?? theme.colorScheme.onSurface,
                ),
              ),
              onTap: () {
                const CustomModalBottomSheet(
                  bottomSheetModal: SelectSupportModal(),
                  bottomSafeArea: true,
                ).openBottomSheet(context: context);
              },
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
