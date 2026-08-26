// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/home/fast_access_controller.dart';
import '../../controllers/scroll_controller_manager.dart';
import '../../res/key/all_controllers_key.dart';
import '../../widgets/common/custom_refresh_indicator.dart';
import '/../controllers/utils/size_controller.dart';
import '/../widgets/calculator/calculator_section.dart';
import '/../widgets/fast_access/fast_access_section.dart';
import '/../widgets/home/home_header_section.dart';
import '/../widgets/home/portfolio/home_portfolio_section.dart';
import '/../widgets/main/home_quick_list.dart';

class HomeBody extends StatefulWidget {
  const HomeBody({super.key});

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  GlobalKey<NavigatorState> portfolioWidgetKey = GlobalKey<NavigatorState>();

  ScrollControllerManager scrollControllerManager = Get.find(
    tag: AllControllersKey.scrollControllerManagerKey,
  );

  FastAccessController fastAccessController = Get.find(
    tag: AllControllersKey.fastAccessControllerKey,
  );

  //TODO: find a better solution for refresh logic
  Key _homeKey = UniqueKey();

  Future<void> _refreshWidgets() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _homeKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomRefreshIndicator(
      onRefresh: _refreshWidgets,
      child: SizedBox(
        key: _homeKey,
        width: SizeController().getWidthOfScreen(context),
        height: SizeController().getHeightOfScreen(context),
        child: SingleChildScrollView(
          controller: scrollControllerManager.getController(
            ScrollControllerManager.homeScrollKey,
          ),
          child: Column(
            children: [
              const HomeHeaderSection(),
              const SizedBox(height: 10),
              const FastAccessSection(),
              Text('version 41'),
              const SizedBox(height: 10),
              const CalculatorSection(),
              const SizedBox(height: 24),
              const HomeQuickList(),
              const SizedBox(height: 24),
              HomePortfolioSection(key: portfolioWidgetKey),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}
