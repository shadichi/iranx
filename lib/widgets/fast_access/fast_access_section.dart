// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:carousel_slider/carousel_slider.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/home/fast_access_controller.dart';
import '../../res/key/all_controllers_key.dart';
import '/../global_configs.dart';
import 'custom_fast_access_grid_section.dart';

class FastAccessSection extends StatefulWidget {
  const FastAccessSection({super.key});

  @override
  State<FastAccessSection> createState() => _FastAccessSectionState();
}

class _FastAccessSectionState extends State<FastAccessSection> {
  int currentIndex = 0;

  List<int> shownItemsLength = [];
  List<Widget> customGridWidgets = [];
  int sliderLength = 0;

  CarouselSliderController carouselController = CarouselSliderController();

  FastAccessController fastAccessController = Get.find(
    tag: AllControllersKey.fastAccessControllerKey,
  );

  @override
  void initState() {
    super.initState();
    setSliderLength();
    setGridLength();
  }

  void setGridLength() {
    for (var i = 0; i < sliderLength; i++) {
      // this expression calculate reminded items
      int length = fastAccessController.fastAccessList.length - (i) * 8;
      // this expression check if reminded items is greater than 8 , set 8 for length and if is smaller than 8 , set remind to 8
      shownItemsLength.add((length / 8).floor() != 0 ? 8 : length % 8);

      // add items for grid
      customGridWidgets.add(
        CustomFastAccessGridSection(
          currentIndex: i,
          itemCount: shownItemsLength[i],
        ),
      );
    }
  }

  void setSliderLength() {
    sliderLength = (fastAccessController.fastAccessList.length / 8).ceil();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Column(
      children: [
        IntrinsicHeight(
          child: CarouselSlider.builder(
            carouselController: carouselController,
            itemCount: sliderLength,
            itemBuilder:
                (BuildContext context, int itemIndex, int pageViewIndex) {
                  return customGridWidgets[itemIndex];
                },
            options: CarouselOptions(
              viewportFraction: 1,
              aspectRatio: fastAccessController.fastAccessList.length <= 4
                  ? 4.6
                  : 2.3,
              enableInfiniteScroll: false,
              autoPlay: false,
              onPageChanged: (index, reason) {
                setState(() {
                  currentIndex = index;
                });
              },
            ),
          ),
        ),
        if (sliderLength != 1) ...[
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(borderRadius: globalBorderRadius * 2.5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < sliderLength; i++)
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: currentIndex == i
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
                          borderRadius: globalBorderRadius,
                        ),
                      ),
                      if (i != sliderLength - 1) const SizedBox(width: 3),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}
