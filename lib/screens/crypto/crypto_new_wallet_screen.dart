// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../models/add_new_wallet.dart';
import '../../models/route/routes_name.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/iconsax.dart';
import '../../widgets/common/snack_bars.dart';
import '../qr_code_scanner_screen.dart';
import '/../controllers/profile/wallet/crypto_wallet_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto/crypto_network.dart';
import '/../res/common/button_style.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/textfield/custom_text_field.dart';

class CryptoNewWalletScreen extends StatefulWidget {
  const CryptoNewWalletScreen({
    required this.symbol,
    required this.cryptoNetwork,
    super.key,
  });

  final String symbol;
  final CryptoNetwork cryptoNetwork;

  @override
  State<CryptoNewWalletScreen> createState() => _CryptoNewWalletScreenState();
}

class _CryptoNewWalletScreenState extends State<CryptoNewWalletScreen> {
  bool isInitValidator = true;
  bool isLoading = false;

  CryptoWalletController cryptoWalletController = CryptoWalletController();

  //all text editing controllers
  TextEditingController walletNameController = TextEditingController();
  TextEditingController walletAddressController = TextEditingController();
  TextEditingController walletMemoTagController = TextEditingController();

  String? walletNameValidator(String value) {
    if (isInitValidator) return null;
    if (value.isEmpty) {
      return 'enter_crypto_wallet_name'.tr;
    }
    return null;
  }

  String? walletAddressValidator(String value) {
    if (isInitValidator) return null;
    if (value.isEmpty) {
      return 'enter_wallet_address'.tr;
    }
    final walletRegex = RegExp(widget.cryptoNetwork.addressRegex);
    if (!walletRegex.hasMatch(value)) {
      return 'crypto_wallet_address_not_valid'.tr;
    }

    return null;
  }

  String? memoTagValidator(String value) {
    if (isInitValidator) return null;
    if (widget.cryptoNetwork.sameAddress &&
        widget.cryptoNetwork.memoRegex != null) {
      final memoRegex = RegExp(widget.cryptoNetwork.memoRegex!);
      if (!memoRegex.hasMatch(value)) {
        return 'crypto_wallet_memo_not_valid'.tr;
      }
    }
    return null;
  }

  Future<void> saveWallet() async {
    //check fields validation
    if (walletNameValidator(walletNameController.text) != null ||
        walletAddressValidator(walletAddressController.text) != null) {
      return;
    }
    if (widget.cryptoNetwork.sameAddress) {
      if (memoTagValidator(walletMemoTagController.text) != null) return;
    }

    //send request
    setState(() {
      isLoading = true;
    });

    //fill save wallet api body data
    AddNewWallet walletBody = AddNewWallet(
      walletAddress: walletAddressController.text,
      network: widget.cryptoNetwork.network,
      cryptoSymbol: widget.symbol,
      walletName: walletNameController.text,
      needMemoTag: widget.cryptoNetwork.sameAddress,
      memoTag: walletMemoTagController.text,
    );

    await cryptoWalletController.addNewWallet(walletData: walletBody).then((
      value,
    ) {
      if (value) {
        //return with true result to update the list
        AppNavigator.pop(result: true);
      } else {
        showSnackBar(
          title: 'error'.tr,
          message: cryptoWalletController.apiMessage,
          type: SnackBarType.fail,
        );
      }
    });
    setState(() {
      isLoading = false;
    });
  }

  bool isButtonEnabled() =>
      (walletNameController.text.isEmpty ||
      walletAddressController.text.isEmpty ||
      isLoading);

  void _handleScanWalletClicked() {
    AppNavigator.push(
      id: RoutesName.qrCodeScannerScreen,
      page: QrCodeScannerScreen(title: 'scan_wallet'.tr),
    ).then((value) {
      setState(() {
        isInitValidator = false;
      });
      if (value != null) {
        setState(() {
          walletAddressController.text = value;
        });
      } else {
        walletAddressController.text = '';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    var width = SizeController().getWidthOfScreen(context);
    var theme = Theme.of(context);

    return CustomScaffold(
      appBarText: 'add_wallet'.tr,
      appBarBottomDivider: true,
      appBarBottomLoading: isLoading,
      bottomSheet: FilledButton(
        style: buttonStyle,
        onPressed: isButtonEnabled() ? null : () async => await saveWallet(),
        child: Text('save_crypto_wallet'.tr),
      ),
      bodyBuilder: (context) {
        return Container(
          width: width,
          padding: globalMargin * 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Text(
                'entry_wallet_network'.trParams({
                  'name': widget.symbol,
                  'network': widget.cryptoNetwork.name,
                }),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 25),
              CustomTextField(
                controller: walletNameController,
                labelText: 'custom_title'.tr,
                parentContext: context,
                errorText: walletNameValidator(walletNameController.text),
                onChanged: (value) => setState(() {
                  isInitValidator = false;
                }),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const SizedBox(width: 20),
                  Text(
                    'wallet_title_will_show_with_this_name'.tr,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              CustomTextField(
                controller: walletAddressController,
                labelText: 'wallet_address'.tr,
                parentContext: context,
                errorText: walletAddressValidator(walletAddressController.text),
                onChanged: (value) => setState(() {
                  isInitValidator = false;
                }),
                suffixIcon: InkWell(
                  borderRadius: globalBorderRadius,
                  onTap: () => _handleScanWalletClicked(),
                  child: Icon(
                    size: 24,
                    Iconsax.scan_linear,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const SizedBox(width: 20),
                  Text(
                    'crypto_wallet_address_desc'.trParams({
                      'name': widget.cryptoNetwork.name,
                    }),
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              if (widget.cryptoNetwork.sameAddress)
                CustomTextField(
                  controller: walletMemoTagController,
                  labelText: 'wallet_tag'.tr,
                  parentContext: context,
                  errorText: memoTagValidator(walletMemoTagController.text),
                  onChanged: (value) => setState(() {
                    isInitValidator = false;
                  }),
                ),
            ],
          ),
        );
      },
    );
  }
}
