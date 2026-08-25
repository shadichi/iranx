// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../models/strapi/strapi_request_input.dart';
import '../shimmer/home_header_section_shimmer.dart';
import '/../controllers/home/dashboard_controller.dart';
import '/../models/slider/app_image_slider.dart';
import '/../res/key/all_controllers_key.dart';
import 'home_slider/home_slider_item/item_slider_section.dart';
import 'home_slider/home_slider_section.dart';

class HomeHeaderSection extends StatefulWidget {
  const HomeHeaderSection({super.key});

  @override
  State<HomeHeaderSection> createState() => _HomeHeaderSectionState();
}

class _HomeHeaderSectionState extends State<HomeHeaderSection> {
  bool isLoading = true;

  DashboardController dashboardController = Get.find(
    tag: AllControllersKey.dashboardControllerKey,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchAllSlider();
    });
  }

  Future<void> _fetchAllSlider() async {
    setState(() => isLoading = true);
    await dashboardController.getDashboardSlider(
      inputs: StrapiRequestInput(filters: {}, populate: '*'),
    );
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return isLoading
        ? const HomeHeaderSectionShimmer()
        : HomeSliderSection(
            slides: dashboardController.sliders
                .map(
                  (AppImageSlider slider) =>
                      ItemSliderSection(appImageSlider: slider),
                )
                .toList(),
          );
  }
}
