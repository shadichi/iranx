// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../models/crypto/crypto_network.dart';
import '/../res/enum/order_type.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/crypto/crypto_details/crypto_network/crypto_network_wrap.dart';
import 'crypto_network/crypto_network_text_field.dart';

class CryptoNetworkSection extends StatefulWidget {
  //only in direct buy section, we need to show transfer fee
  final bool needToShowTransferFee;
  const CryptoNetworkSection({super.key, this.needToShowTransferFee = false});

  @override
  State<CryptoNetworkSection> createState() => _CryptoNetworkSectionState();
}

class _CryptoNetworkSectionState extends State<CryptoNetworkSection> {
  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  List<CryptoNetwork> networks = [];

  void listCryptoNetwork() {
    if (cryptoCalculatorController.crypto == null) return;

    if (cryptoCalculatorController.isCryptoManSellTypeSelected()) {
      networks = cryptoCalculatorController.crypto!.cryptoManNetworks;
    } else {
      networks = switch (cryptoCalculatorController.cryptoOrderType.value) {
        OrderType.sellToIranicard =>
          cryptoCalculatorController.crypto!.sellToIraniCardNetworks,
        OrderType.buyFromIranicard =>
          cryptoCalculatorController.crypto!.buyFromIraniCardNetworks,
      };
    }
  }

  @override
  void initState() {
    listCryptoNetwork();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CryptoCalculatorController>(
      tag: AllControllersKey.cryptoCalculatorControllerKey,
      builder: (controller) {
        // Determine whether to use DropDown or Wrap based on network length
        Widget networkWidget = (networks.length > 3)
            ? CryptoNetworkTextField(
                cryptoNetwork: networks,
                needToShowTransferFee: widget.needToShowTransferFee,
              )
            : CryptoNetworkWrap(
                cryptoNetwork: networks,
                needToShowTransferFee: widget.needToShowTransferFee,
              );

        return networkWidget;
      },
    );
  }
}
