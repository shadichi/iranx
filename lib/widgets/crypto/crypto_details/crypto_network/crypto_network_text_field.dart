// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../res/iconsax.dart';
import '../../../common/custom_modal_bottom_sheet.dart';
import '../../../textfield/custom_text_field.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../models/crypto/crypto_network.dart';
import '/../res/key/all_controllers_key.dart';
import 'select_crypto_network_modal.dart';

class CryptoNetworkTextField extends StatefulWidget {
  final List<CryptoNetwork> cryptoNetwork;
  final bool needToShowTransferFee;

  const CryptoNetworkTextField({
    super.key,
    required this.cryptoNetwork,
    this.needToShowTransferFee = false,
  });

  @override
  State<CryptoNetworkTextField> createState() => _CryptoNetworkTextFieldState();
}

class _CryptoNetworkTextFieldState extends State<CryptoNetworkTextField> {
  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      parentContext: context,
      labelText: 'choose_network'.tr,
      enabled:
          !cryptoCalculatorController.productHasStock &&
          cryptoCalculatorController.isSelectedTradeActive,
      controller: cryptoCalculatorController.networkTextEditingController,
      readOnly: true,
      keyboardType: TextInputType.none,
      textAlign: TextAlign.end,
      suffixIcon: const Icon(Iconsax.arrow_down_1_linear),
      onTap: () {
        CustomModalBottomSheet(
          bottomSheetModal: SelectCryptoNetworkModal(
            crypto: cryptoCalculatorController.crypto,
            cryptoNetworks: widget.cryptoNetwork,
            needToShowTransferFee: widget.needToShowTransferFee,
          ),
          actionOnCloseModal: (_) {
            //lose focus
            FocusManager.instance.primaryFocus?.unfocus();
          },
        ).openBottomSheet(context: context);
      },
    );
  }
}
