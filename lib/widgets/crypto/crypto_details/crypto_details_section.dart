// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../alert/custom_alert.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../models/alert/alert_type.dart';
import '/../res/enum/alert_types.dart';
import '/../res/enum/order_type.dart';
import '/../res/key/all_controllers_key.dart';
import 'crypto_input_section.dart';

class CryptoDetailsSection extends StatefulWidget {
  final bool? didPaymentFailed;

  const CryptoDetailsSection({super.key, this.didPaymentFailed});

  @override
  State<CryptoDetailsSection> createState() => _CryptoDetailsSectionState();
}

class _CryptoDetailsSectionState extends State<CryptoDetailsSection>
    with SingleTickerProviderStateMixin {
  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  bool didPaymentFailedDismissed = false;

  Color? tabBarColor;

  @override
  void initState() {
    cryptoCalculatorController.setTabController = TabController(
      length: 2,
      vsync: this,
      initialIndex:
          cryptoCalculatorController.cryptoOrderType.value ==
              OrderType.buyFromIranicard
          ? 0
          : 1,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      cryptoCalculatorController.custodialChecker();
    });

    super.initState();
  }

  void _getSelectedTabColor() {
    var theme = Theme.of(context);
    Color color;

    if (!cryptoCalculatorController.isSelectedTradeActive) {
      color = theme.colorScheme.surfaceContainerHighest;
    }

    color = theme.colorScheme.primaryContainer;

    setState(() {
      tabBarColor = color;
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    //update color
    _getSelectedTabColor();

    return SizedBox(
      width: width,
      child: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 24),
                //show error if payment time finished
                if ((widget.didPaymentFailed ?? false) &&
                    !didPaymentFailedDismissed) ...[
                  CustomAlert(
                    alertType: AlertType(
                      type: AlertTypes.fail,
                      alertTitle: 'failed_purchase'.tr,
                      alertDesc: 'please_retry_purchase'.tr,
                      button: null,
                    ),
                    padding: globalMargin * 4,
                    needIcon: false,
                    onDismiss: () {
                      setState(() {
                        didPaymentFailedDismissed = true;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                ],
                Padding(
                  padding: globalMargin * 4,
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: globalBorderRadius * 2,
                      border: Border.all(
                        color: theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    child: GetBuilder<CryptoCalculatorController>(
                      tag: AllControllersKey.cryptoCalculatorControllerKey,
                      init: cryptoCalculatorController,
                      builder: (_) {
                        return TabBar(
                          onTap: (index) {
                            //set color of tabs
                            _getSelectedTabColor();

                            if (index == 0) {
                              cryptoCalculatorController.setCryptoOrderType =
                                  OrderType.buyFromIranicard;
                            } else if (index == 1) {
                              cryptoCalculatorController.setCryptoOrderType =
                                  OrderType.sellToIranicard;
                            }
                            cryptoCalculatorController
                              ..checkForActivationOfCustodialForCrypto()
                              ..custodialChecker()
                              ..resetCryptoRelatedValue();
                          },
                          controller: cryptoCalculatorController.tabController,
                          labelStyle: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                          unselectedLabelStyle: theme.textTheme.bodyMedium
                              ?.copyWith(color: theme.colorScheme.onSurface),
                          dividerHeight: 1,
                          dividerColor: Colors.transparent,
                          indicator: BoxDecoration(
                            borderRadius: globalBorderRadius * 1.5,
                            color: tabBarColor,
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicatorPadding: const EdgeInsets.all(2),
                          tabs: [
                            Tab(child: Text('buy'.tr)),
                            Tab(child: Text('sell'.tr)),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        body: cryptoCalculatorController.tabController?.index == 0
            ? CryptoInputSection(key: ValueKey(OrderType.buyFromIranicard.name))
            : CryptoInputSection(key: ValueKey(OrderType.sellToIranicard.name)),
      ),
    );
  }
}
