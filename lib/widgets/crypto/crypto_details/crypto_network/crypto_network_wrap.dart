// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../screens/crypto/reset_crypto_related_values_params.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto/crypto_network.dart';
import '/../res/enum/order_type.dart';
import '/../res/key/all_controllers_key.dart';

class CryptoNetworkWrap extends StatefulWidget {
  final List<CryptoNetwork> cryptoNetwork;
  final bool needToShowTransferFee;

  const CryptoNetworkWrap({
    super.key,
    required this.cryptoNetwork,
    this.needToShowTransferFee = false,
  });

  @override
  State<CryptoNetworkWrap> createState() => _CryptoNetworkWrapState();
}

class _CryptoNetworkWrapState extends State<CryptoNetworkWrap> {
  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  bool isNetworkEnabled(int index) {
    if (!cryptoCalculatorController.isSelectedTradeActive ||
        cryptoCalculatorController.productHasStock) {
      return false;
    }

    return switch (cryptoCalculatorController.cryptoOrderType.value) {
      OrderType.sellToIranicard => widget.cryptoNetwork[index].depositEnable,
      OrderType.buyFromIranicard => widget.cryptoNetwork[index].withdrawEnable,
    };
  }

  Future<void> setSelectedNetwork(int index, bool selected) async {
    cryptoCalculatorController.needSetInitialNetwork = false;
    cryptoCalculatorController.setSelectedNetworkIndex = selected ? index : -1;
    if (selected) {
      cryptoCalculatorController.setSelectedNetwork(
        widget.cryptoNetwork[index],
      );
    } else {
      cryptoCalculatorController.setSelectedNetwork(null);
    }
    cryptoCalculatorController.minMaxCalculator();
    cryptoCalculatorController.resetCryptoRelatedValue(
      params: ResetCryptoRelatedValuesParams().defaultValues.copyWith(
        networkReset: false,
        resetEnteredValues: false,
        needPriceReset: false,
        needResetBuyType: false,
        needResetSellType: false,
        needResetInitialNetwork: false,
      ),
    );
    if (selected && cryptoCalculatorController.qtyController.text.isNotEmpty) {
      cryptoCalculatorController.setQtyControllerText(
        cryptoCalculatorController.qtyController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return Wrap(
      spacing: 5,
      runSpacing: 5,
      children: List.generate(widget.cryptoNetwork.length, (int index) {
        return IntrinsicWidth(
          child: Padding(
            padding: EdgeInsets.only(left: globalMargin.left),
            child: Column(
              children: [
                FilterChip(
                  showCheckmark: false,
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  label: SizedBox(
                    height: 32,
                    child: Center(
                      child: Text(widget.cryptoNetwork[index].name),
                    ),
                  ),
                  side: BorderSide(
                    color:
                        cryptoCalculatorController.selectedNetworkIndex == index
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline,
                  ),
                  selected:
                      cryptoCalculatorController.selectedNetworkIndex == index,
                  onSelected: isNetworkEnabled(index)
                      ? (bool selected) async {
                          await setSelectedNetwork(index, selected);
                        }
                      : null,
                ),
                if (widget.needToShowTransferFee) ...[
                  const SizedBox(height: 6),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: '${'transfer_fee'.tr}: ',
                          style: theme.textTheme.bodySmall,
                        ),
                        TextSpan(
                          text: '${cryptoCalculatorController.crypto?.symbol} ',
                          style: theme.textTheme.bodySmall,
                        ),
                        TextSpan(
                          text: TextsController().convertDigitsByLocale(
                            TextsController().removeTrailingZeros(
                              widget.cryptoNetwork[index].withdrawFee ?? '',
                            ),
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
