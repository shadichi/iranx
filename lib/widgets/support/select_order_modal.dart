// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';

// Project imports:
import '../../controllers/profile/support_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '/../global_configs.dart';
import '/../res/iconsax.dart';
import '/res/key/all_controllers_key.dart';

class SelectOrderModal extends StatefulWidget {
  final TextEditingController orderTextEditingController;

  const SelectOrderModal({super.key, required this.orderTextEditingController});

  @override
  State<SelectOrderModal> createState() => _SelectOrderModalState();
}

class _SelectOrderModalState extends State<SelectOrderModal> {
  SupportController supportController = Get.find(
    tag: AllControllersKey.supportControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return ListView(
      shrinkWrap: true,
      controller: ModalScrollController.of(context),
      children: List.generate(
        supportController.ticketOrders.length,
        (index) => ListTile(
          contentPadding: globalMargin * 5,
          horizontalTitleGap: 10,
          leading: supportController.selectedOrderIndex.value == index
              ? Icon(
                  Iconsax.tick_circle_linear,
                  color: theme.colorScheme.primary,
                )
              : const SizedBox(width: 10),
          title: Text(
            supportController.getTicketOrderDisplayText(index),
            style: theme.textTheme.labelLarge?.copyWith(
              color: supportController.selectedOrderIndex.value == index
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
            ),
          ),
          onTap: () {
            supportController.selectedOrderIndex.value = index;
            widget.orderTextEditingController.text = supportController
                .getTicketOrderDisplayText(index);
            AppNavigator.pop(result: true);
          },
        ),
      ),
    );
  }
}
