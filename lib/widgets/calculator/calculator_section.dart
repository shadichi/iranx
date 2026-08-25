// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../models/crypto/crypto.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../common/snack_bars.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/crypto/trade_controller.dart';
import '/../global_configs.dart';
import '/../res/enum/order_type.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/calculator/calculator_input_section.dart';
import '/../widgets/shimmer/calculator_shimmer.dart';

class CalculatorSection extends StatefulWidget {
  const CalculatorSection({super.key});

  @override
  State<CalculatorSection> createState() => _CalculatorSectionState();
}

class _CalculatorSectionState extends State<CalculatorSection>
    with SingleTickerProviderStateMixin {
  bool isLoading = true;

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  @override
  void initState() {
    super.initState();
    cryptoCalculatorController.setCalculatorTabController = TabController(
      length: 2,
      vsync: this,
    );
    SchedulerBinding.instance.addPostFrameCallback((_) {
      fetchCryptoDetail(symbol: tradeController.defaultCrypto);
    });
  }

  Future<void> fetchCryptoDetail({required String symbol}) async {
    setState(() {
      isLoading = true;
    });
    cryptoCalculatorController.clearCalculatorFormData();

    Crypto? cryptoDetail = await tradeController.getCryptoDetails(
      symbol: symbol,
    );

    if (cryptoDetail != null) {
      //set crypto in controller to use for other widget
      cryptoCalculatorController.setCryptoCalculator = cryptoDetail;
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: tradeController.apiMessage,
        type: SnackBarType.fail,
      );
    }

    setState(() {
      isLoading = false;
    });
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
              cryptoCalculatorController.clearCalculatorFormData();

              //Change crypto order type base on index
              if (index == 0) {
                cryptoCalculatorController.setCalculatorOrderType =
                    OrderType.buyFromIranicard;
              } else if (index == 1) {
                cryptoCalculatorController.setCalculatorOrderType =
                    OrderType.sellToIranicard;
              }

              // Update one Unit Currency Price Ui
              setState(() {});
            },
            controller: cryptoCalculatorController.calculatorTabController,
            labelStyle: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
            unselectedLabelStyle: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
            dividerHeight: 1,
            dividerColor: theme.colorScheme.primaryContainer,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: const EdgeInsets.all(2),
            tabs: [
              Tab(child: Text('buy'.tr)),
              Tab(child: Text('sell'.tr)),
            ],
          ),
          if (isLoading) ...[
            const CalculatorShimmer(),
          ] else ...[
            CalculatorInputSection(
              actionOnCloseModal: (value) async {
                //Fetch crypto detail if value is provided
                if (value != null) {
                  await fetchCryptoDetail(symbol: value);
                }
              },
            ),
          ],
        ],
      ),
    );
  }
}
