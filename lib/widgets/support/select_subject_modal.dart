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
import '/../res/key/all_controllers_key.dart';

class SelectSubjectModal extends StatefulWidget {
  const SelectSubjectModal({super.key});

  @override
  State<SelectSubjectModal> createState() => _SelectSubjectModalState();
}

class _SelectSubjectModalState extends State<SelectSubjectModal> {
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
        supportController.department!.subjects.length,
        (index) => ListTile(
          contentPadding: globalMargin * 5,
          horizontalTitleGap: 10,
          leading: supportController.selectedSubjectIndex.value == index
              ? Icon(
                  Iconsax.tick_circle_linear,
                  color: theme.colorScheme.primary,
                )
              : const SizedBox(width: 10),
          title: Text(
            supportController.department!.subjects[index].title.tr.replaceAll(
              'iranicard'.tr,
              'iran_exchange'.tr,
            ),
            style: theme.textTheme.labelLarge?.copyWith(
              color: supportController.selectedSubjectIndex.value == index
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
            ),
          ),
          onTap: () {
            setState(() {
              supportController.selectedSubjectIndex.value = index;
              supportController.newTicketSubject.value = supportController
                  .department!
                  .subjects[index]
                  .title
                  .replaceAll('iranicard'.tr, 'iran_exchange'.tr);
              supportController.selectedOrderIndex.value = -1;
              AppNavigator.pop(result: true);
            });
          },
        ),
      ),
    );
  }
}
