// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../controllers/routes/app_navigator.dart';
import '../controllers/swap/swap_controller.dart';
import '../global_configs.dart';
import '../models/route/routes_name.dart';
import '../models/strapi/strapi_request_input.dart';
import '../res/enum/strapi_filter_type.dart';
import '../res/key/all_controllers_key.dart';
import '../widgets/common/custom_scaffold.dart';
import '../widgets/faq/faq_question_list_section.dart';
import '../widgets/swap/swap_calculator_section.dart';
import '../widgets/swap/swap_history_list_section.dart';

class SwapScreen extends StatefulWidget {
  final String? source;

  const SwapScreen({super.key, this.source});

  @override
  State<SwapScreen> createState() => _SwapScreenState();
}

class _SwapScreenState extends State<SwapScreen> {
  // Put swap controller
  final swapController = Get.put(
    SwapController(),
    tag: AllControllersKey.swapControllerKey,
  );
  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          AppNavigator.go(route: widget.source ?? '/${RoutesName.homeScreen}');
        }
      },
      appBarBackButtonTap: () {
        AppNavigator.go(route: widget.source ?? '/${RoutesName.homeScreen}');
      },
      appBarText: 'swap'.tr,
      appBarTitleSpacing: 0,
      isSafeAreaBottom: false,
      appBarBottomDivider: true,
      bodyBuilder: (BuildContext context) {
        return SingleChildScrollView(
          child: Padding(
            padding: globalMargin * 4,
            child: Column(
              children: [
                const SizedBox(height: 16),
                const SwapCalculatorSection(),
                const SizedBox(height: 16),
                SwapHistoryListSection(
                  key: Key('SwapScreen${swapController.maxSwapHistoryLength}'),
                  maxLength: swapController.maxSwapHistoryLength,
                ),
                const SizedBox(height: 16),
                FaqQuestionListSection(
                  title: Text('faq'.tr),
                  padding: globalMargin * 4,
                  inputs: StrapiRequestInput(
                    populate: StrapiFaqFilterType.question.name,
                    filters: {
                      StrapiFaqFilterType.faqCategory: StrapiFaqType.swap.name,
                    },
                  ),
                ),
                const SizedBox(height: 50),
              ],
            ),
          ),
        );
      },
    );
  }
}
