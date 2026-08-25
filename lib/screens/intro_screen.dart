// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../controllers/assets_controller.dart';
import '../controllers/landing_intro_controller.dart';
import '../controllers/routes/app_navigator.dart';
import '../controllers/theme_controller.dart';
import '../res/assets.dart';
import '../res/common/button_style.dart';
import '../res/key/all_controllers_key.dart';
import '../widgets/common/custom_scaffold.dart';
import '../widgets/common/stages_bar.dart';
import '../widgets/intro_item.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  AssetsController assetsController = Get.find(
    tag: AllControllersKey.assetsControllerKey,
  );

  LandingIntroController landingIntroController = Get.find(
    tag: AllControllersKey.landingIntroControllerKey,
  );

  ThemeController themeController = Get.find(
    tag: AllControllersKey.themeControllerKey,
  );

  int currentIndex = 0;
  final PageController pageController = PageController(initialPage: 0);

  // list of on boarding pages
  List<IntroItem> items = [];

  void _goToNextStep() {
    if (currentIndex < items.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      navigateToHomeScreen();
    }
  }

  void _goToPreviousStep() {
    if (currentIndex > 0) {
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void navigateToHomeScreen() {
    //set seenIntro to true
    landingIntroController.setSeenIntroStatus(true);

    //go to home screen
    AppNavigator.goToDefaultRoute();
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fillIntroItems();
    });
    super.initState();
  }

  void _fillIntroItems() {
    items = [
      IntroItem(
        logo: SvgPicture.asset(
          assetsController.getAsset(
            Assets.of(context).images.svgs.intro.intro_1_svg,
          ),
        ),
        title: 'welcome_to_iranicard_s_specialized_crypto'.tr,
        description: 'buy_and_sell_more_than_five_thousand_crypto'.tr,
      ),
      IntroItem(
        logo: SvgPicture.asset(
          assetsController.getAsset(
            Assets.of(context).images.svgs.intro.intro_2_svg,
          ),
        ),
        title: 'trade_more_than_five_thousand_crypto'.tr,
        description: 'with_keeping_and_selling_capability'.tr,
      ),
      IntroItem(
        logo: SvgPicture.asset(
          assetsController.getAsset(
            Assets.of(context).images.svgs.intro.intro_3_svg,
          ),
        ),
        title: 'iran_exchange_start_of_investing_journey'.tr,
        description: 'fast_easy_trading'.tr,
      ),
    ];
    //fill list for ui
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBar: AppBar(
        leading: null,
        automaticallyImplyLeading: false,
        forceMaterialTransparency: true,
        elevation: 0,
        centerTitle: true,
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TextButton(
              onPressed: navigateToHomeScreen,
              child: Text(
                'close'.tr,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: SvgPicture.asset(
                  assetsController.getAsset(
                    themeController.currentTheme == ThemeMode.light
                        ? Assets.of(context).images.svgs.irx_main_logo_light_svg
                        : Assets.of(
                            context,
                          ).images.svgs.irx_main_logo_black_svg,
                  ),
                ),
              ),
            ),
            Opacity(
              opacity: 0,
              child: TextButton(
                onPressed: null,
                child: Text(
                  'close'.tr,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (currentIndex != 0) ...[
            TextButton(
              onPressed: _goToPreviousStep,
              style: buttonStyle.copyWith(
                fixedSize: const WidgetStatePropertyAll(Size(133, 48)),
              ),
              child: Text(
                'previous'.tr,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ] else ...[
            const SizedBox.shrink(),
          ],
          FilledButton(
            onPressed: _goToNextStep,
            style: buttonStyle.copyWith(
              fixedSize: const WidgetStatePropertyAll(Size(133, 48)),
            ),
            child: Text(
              'next'.tr,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onPrimary,
              ),
            ),
          ),
        ],
      ),
      bodyBuilder: (context) {
        return Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: pageController,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  IntroItem item = items[index];
                  return IntroItem(
                    logo: item.logo,
                    title: item.title,
                    description: item.description,
                  );
                },
                onPageChanged: (index) {
                  setState(() {
                    currentIndex = index;
                  });
                },
              ),
            ),
            StagesBar(
              totalSteps: items.length,
              currentStep: currentIndex,
              isSlider: true,
            ),
            const SizedBox(height: 150),
          ],
        );
      },
    );
  }
}
