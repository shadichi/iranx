// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../global_configs.dart';
import '../../models/route/routes_name.dart';
import '../../widgets/common/custom_scaffold.dart';
import '../../widgets/swap/swap_history_list_section.dart';

class SwapHistoryScreen extends StatefulWidget {
  final String? source;

  const SwapHistoryScreen({super.key, this.source});

  @override
  State<SwapHistoryScreen> createState() => _SwapHistoryScreenState();
}

class _SwapHistoryScreenState extends State<SwapHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      appBarText: 'swap_history'.tr,
      appBarTitleSpacing: 0,
      appBarBottomDivider: true,
      isSafeAreaBottom: false,
      appBarBackButtonTap: () {
        AppNavigator.go(route: widget.source ?? '/${RoutesName.profileScreen}');
      },
      bodyBuilder: (BuildContext context) {
        return SwapHistoryListSection(
          key: const Key('SwapHistoryScreen'),
          padding: globalMargin * 4,
        );
      },
    );
  }
}
