// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/tether_gold/gold_crypto_calculator_controller.dart';
import '/../global_configs.dart';
import '/../res/enum/order_type.dart';
import '/../res/key/all_controllers_key.dart';
import 'tether_gold_calculator_input_section.dart';

class TetherGoldCalculatorSection extends StatefulWidget {
  const TetherGoldCalculatorSection({super.key});

  @override
  State<TetherGoldCalculatorSection> createState() =>
      _TetherGoldCalculatorSectionState();
}

class _TetherGoldCalculatorSectionState
    extends State<TetherGoldCalculatorSection>
    with SingleTickerProviderStateMixin {
  final GoldCryptoCalculatorController goldCryptoCalculatorController = Get.put(
    GoldCryptoCalculatorController(),
    tag: AllControllersKey.goldCryptoCalculatorControllerKey,
  );

  @override
  void initState() {
    super.initState();
    // init tab controller
    goldCryptoCalculatorController.setCalculatorTabController = TabController(
      length: 2,
      vsync: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Card(
      margin: globalMargin * 4,
      color: theme.colorScheme.surfaceContainerLowest,
      shadowColor: theme.colorScheme.outlineVariant,
      shape: RoundedRectangleBorder(borderRadius: globalBorderRadius * 2),
      child: Column(
        children: [
          TabBar(
            onTap: (index) {
              //Clear text controller value if network change
              goldCryptoCalculatorController.clearCalculatorFormData();

              //Change crypto order type base on index
              goldCryptoCalculatorController.setCryptoOrderType = index == 0
                  ? OrderType.buyFromIranicard
                  : OrderType.sellToIranicard;
            },
            controller: goldCryptoCalculatorController.calculatorTabController,
            labelStyle: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
            unselectedLabelStyle: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
            dividerHeight: 1,
            dividerColor: theme.colorScheme.primaryContainer,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: [
              Tab(child: Text('buy'.tr)),
              Tab(child: Text('sell'.tr)),
            ],
          ),
          const TetherGoldCalculatorInputSection(),
        ],
      ),
    );
  }
}
