// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/home/fast_access_controller.dart';
import '../../global_configs.dart';
import '../../res/key/all_controllers_key.dart';
import 'fast_access_list_item.dart';

class CustomFastAccessGridSection extends StatefulWidget {
  final int itemCount;
  final int currentIndex;

  const CustomFastAccessGridSection({
    super.key,
    required this.itemCount,
    required this.currentIndex,
  });

  @override
  State<CustomFastAccessGridSection> createState() =>
      _CustomFastAccessGridSectionState();
}

class _CustomFastAccessGridSectionState
    extends State<CustomFastAccessGridSection> {
  FastAccessController fastAccessController = Get.find(
    tag: AllControllersKey.fastAccessControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => GridView.builder(
        primary: false,
        padding: globalMargin * 6,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: fastAccessController.fastAccessList.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 5,
          mainAxisSpacing: 0,
        ),
        itemBuilder: (BuildContext context, int index) {
          int realIndex = index + (widget.currentIndex * 8);

          if (realIndex >= fastAccessController.fastAccessList.length) {
            return const SizedBox.shrink();
          }
          return FastAccessListItem(
            fastAccess: fastAccessController.fastAccessList[realIndex],
          );
        },
      ),
    );
  }
}
