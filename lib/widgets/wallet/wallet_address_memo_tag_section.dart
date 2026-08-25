// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/authentication/auth_controller.dart';
import '../../controllers/crypto/crypto_calculator_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../global_configs.dart';
import '../../models/crypto/crypto_network.dart';
import '../../models/route/routes_name.dart';
import '../../res/key/all_controllers_key.dart';
import '../../screens/crypto/crypto_wallets_screen.dart';
import '../../screens/qr_code_scanner_screen.dart';
import '../textfield/custom_text_field.dart';
import '/../res/iconsax.dart';

class WalletAddressMemoTagSection extends StatefulWidget {
  final String cryptoSymbol;
  final CryptoNetwork network;
  final TextEditingController addressTextEditingController;
  final TextEditingController? memoTagTextEditingController;
  final bool needMemoTag;
  final bool needMemoTagCheck;
  final VoidCallback changeMemoStatus;
  final EdgeInsets padding;
  final Function(String?, String?)? actionOnSelectWallet;
  final Function(bool)? addressValidation;
  final Function(bool)? memoTagValidation;

  const WalletAddressMemoTagSection({
    super.key,
    required this.cryptoSymbol,
    required this.network,
    required this.addressTextEditingController,
    this.memoTagTextEditingController,
    required this.needMemoTag,
    required this.needMemoTagCheck,
    required this.changeMemoStatus,
    this.padding = EdgeInsets.zero,
    this.actionOnSelectWallet,
    this.addressValidation,
    this.memoTagValidation,
  });

  @override
  State<WalletAddressMemoTagSection> createState() =>
      _WalletAddressMemoTagSectionState();
}

class _WalletAddressMemoTagSectionState
    extends State<WalletAddressMemoTagSection> {
  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  CryptoCalculatorController cryptoCalculatorController = Get.find(
    tag: AllControllersKey.cryptoCalculatorControllerKey,
  );

  bool isInitValidator = true;

  String? walletAddressValidator(String value) {
    if (isInitValidator) return null;
    final walletRegex = RegExp(widget.network.addressRegex);
    if (!walletRegex.hasMatch(value)) {
      widget.addressValidation?.call(false);
      return 'crypto_wallet_address_not_valid'.tr;
    }

    widget.addressValidation?.call(true);
    return null;
  }

  String? memoTagValidator(String value) {
    if (isInitValidator) return null;

    var network = widget.network;
    if (network.sameAddress && network.memoRegex != null) {
      final memoRegex = RegExp(network.memoRegex!);
      if (!memoRegex.hasMatch(value)) {
        widget.memoTagValidation?.call(false);
        return 'crypto_wallet_memo_not_valid'.tr;
      }
    }
    widget.memoTagValidation?.call(true);
    return null;
  }

  void _handleScanWalletClicked() {
    AppNavigator.push(
      id: RoutesName.qrCodeScannerScreen,
      page: QrCodeScannerScreen(title: 'scan_wallet'.tr),
    ).then((value) {
      setState(() => isInitValidator = false);

      if (value != null) {
        setState(() {
          widget.addressTextEditingController.text = value;
        });
      } else {
        widget.addressTextEditingController.text = '';
      }

      //call actionOnSelectWallet
      if (widget.actionOnSelectWallet != null) {
        widget.actionOnSelectWallet!(value, null);
      }
    });
  }

  void _handleChooseWalletClicked() {
    if (!authController.isAuth) {
      //open login screen
      authController.navigateToAuthScreen(
        context: context,
        actionOnCloseLogin: (value) {
          cryptoCalculatorController.update();
        },
      );
    } else {
      // If user select wallet send address to choose in wallet screen
      String? selectedAddress;
      if (widget.addressTextEditingController.text.trim().isNotEmpty) {
        selectedAddress = widget.addressTextEditingController.text.trim();
      }

      AppNavigator.push(
        id: RoutesName.cryptoWalletsScreen,
        page: CryptoWalletsScreen(
          symbol: widget.cryptoSymbol,
          cryptoNetwork: widget.network,
          selectedAddress: selectedAddress,
        ),
      ).then((value) async {
        if (value != null) {
          (String, String?) result = value;

          setState(() => isInitValidator = false);

          setState(() {
            widget.addressTextEditingController.text = result.$1;

            widget.memoTagTextEditingController?.text = result.$2 ?? '';
          });

          //call actionOnSelectWallet
          if (widget.actionOnSelectWallet != null) {
            widget.actionOnSelectWallet!(result.$1, result.$2);
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Padding(
      padding: widget.padding,
      child: Column(
        children: [
          CustomTextField(
            controller: widget.addressTextEditingController,
            labelText: 'destination_wallet_address'.tr,
            parentContext: context,
            errorText: walletAddressValidator(
              widget.addressTextEditingController.text,
            ),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: globalBorderRadius,
                  onTap: () => _handleScanWalletClicked(),
                  child: Icon(
                    size: 24,
                    Iconsax.scan_linear,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                InkWell(
                  borderRadius: globalBorderRadius,
                  onTap: () => _handleChooseWalletClicked(),
                  child: Icon(
                    size: 24,
                    Iconsax.wallet_check_linear,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
              ],
            ),
            scrollPadding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 350,
            ),
            needFormatTextFieldNumber: true,
            onChanged: (String value) {
              setState(() => isInitValidator = false);
            },
            supporting: Text(
              'this_address_belongs_to_network'.trParams({
                'network': widget.network.name,
              }),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          //show memo tag when sameAddress
          if (widget.needMemoTag) ...[
            const SizedBox(height: 24),
            CustomTextField(
              enabled: !widget.needMemoTagCheck,
              controller: widget.memoTagTextEditingController,
              labelText: 'wallet_tag'.tr,
              parentContext: context,
              errorText: memoTagValidator(
                widget.memoTagTextEditingController?.text ?? '',
              ),
              scrollPadding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 350,
              ),
              needFormatTextFieldNumber: true,
              onChanged: (String value) {
                setState(() => isInitValidator = false);
              },
            ),
            Row(
              children: [
                SizedBox(
                  width: 20,
                  child: Checkbox(
                    visualDensity: VisualDensity.compact,
                    value: widget.needMemoTagCheck,
                    side: BorderSide(
                      width: 1.5,
                      color: theme.colorScheme.outline,
                    ),
                    onChanged: (value) => widget.changeMemoStatus(),
                  ),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: InkWell(
                    onTap: widget.changeMemoStatus,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    child: Text(
                      'i_dont_have_memo'.tr,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
