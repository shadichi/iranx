// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../controllers/routes/app_navigator.dart';
import '../../../../screens/crypto/reset_crypto_related_values_params.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto/crypto.dart';
import '/../models/crypto/crypto_network.dart';
import '/../res/enum/order_type.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';

class SelectCryptoNetworkModal extends StatefulWidget {
  final Crypto? crypto;
  final List<CryptoNetwork> cryptoNetworks;
  final bool needToShowTransferFee;

  const SelectCryptoNetworkModal({
    super.key,
    this.crypto,
    required this.cryptoNetworks,
    required this.needToShowTransferFee,
  });

  @override
  State<SelectCryptoNetworkModal> createState() =>
      _SelectCryptoNetworkModalState();
}

class _SelectCryptoNetworkModalState extends State<SelectCryptoNetworkModal> {
  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  bool isNetworkEnabled(CryptoNetwork cryptoNetwork) {
    if (!cryptoCalculatorController.isSelectedTradeActive ||
        cryptoCalculatorController.productHasStock) {
      return false;
    }

    return switch (cryptoCalculatorController.cryptoOrderType.value) {
      OrderType.sellToIranicard => cryptoNetwork.depositEnable,
      OrderType.buyFromIranicard => cryptoNetwork.withdrawEnable,
    };
  }

  Future<void> _setSelectedNetwork(CryptoNetwork cryptoNetwork) async {
    cryptoCalculatorController.needSetInitialNetwork = false;
    cryptoCalculatorController.setSelectedNetworkIndex = widget.cryptoNetworks
        .indexWhere((entry) => entry.network == cryptoNetwork.network);
    cryptoCalculatorController.setSelectedNetwork(cryptoNetwork);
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

    //fill network text
    cryptoCalculatorController.networkTextEditingController.text =
        cryptoNetwork.network;

    if (cryptoCalculatorController.qtyController.text.isNotEmpty) {
      cryptoCalculatorController.setQtyControllerText(
        cryptoCalculatorController.qtyController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return ListView.builder(
      shrinkWrap: true,
      itemCount: widget.cryptoNetworks.length,
      itemBuilder: (BuildContext context, int index) {
        CryptoNetwork cryptoNetwork = widget.cryptoNetworks[index];

        bool isEnabled = isNetworkEnabled(cryptoNetwork);

        return InkWell(
          onTap: () {
            if (isEnabled) {
              _setSelectedNetwork(cryptoNetwork);
              //close modal
              AppNavigator.pop();
            }
          },
          splashColor: theme.colorScheme.primary.withValues(alpha: 0.08),
          highlightColor: theme.colorScheme.primary.withValues(alpha: 0.08),
          child: Opacity(
            opacity: isEnabled ? 1 : 0.5,
            child: ListTile(
              selected:
                  cryptoCalculatorController.selectedNetworkIndex == index,
              horizontalTitleGap: 0,
              contentPadding: EdgeInsets.zero,
              title: Row(
                children: [
                  const SizedBox(width: 16),
                  if (widget.needToShowTransferFee) ...[
                    RichText(
                      textAlign: TextAlign.right,
                      maxLines: 2,
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${'transfer_fee'.tr}: ',
                            style: theme.textTheme.bodySmall,
                          ),
                          TextSpan(
                            text: widget.crypto?.symbol,
                            style: theme.textTheme.bodySmall,
                          ),
                          TextSpan(
                            text:
                                ' ${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(cryptoNetwork.withdrawFee ?? ''))}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    Text(
                      cryptoNetwork.network,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ],
                  Expanded(
                    child: Text(
                      maxLines: 2,
                      '${cryptoNetwork.name}  ',
                      textAlign: TextAlign.left,
                    ),
                  ),
                  if (cryptoCalculatorController.selectedNetworkIndex ==
                      index) ...[
                    Padding(
                      padding: globalMargin * 2,
                      child: Icon(
                        Iconsax.tick_circle_linear,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ] else ...[
                    const SizedBox(width: 16),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
