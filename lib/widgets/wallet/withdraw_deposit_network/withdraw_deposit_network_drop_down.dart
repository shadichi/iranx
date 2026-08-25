// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto/crypto_network.dart';
import '/../widgets/textfield/custom_drop_down_text_field.dart';

class WithdrawDepositNetworkDropDown extends StatefulWidget {
  final List<CryptoNetwork> cryptoNetwork;
  final Function(CryptoNetwork? network) onSelect;

  const WithdrawDepositNetworkDropDown({
    super.key,
    required this.cryptoNetwork,
    required this.onSelect,
  });

  @override
  State<WithdrawDepositNetworkDropDown> createState() =>
      _WithdrawDepositNetworkDropDownState();
}

class _WithdrawDepositNetworkDropDownState
    extends State<WithdrawDepositNetworkDropDown> {
  FocusNode networkFocusNode = FocusNode(canRequestFocus: false);

  TextEditingController networkTextEditingController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return CustomDropdownTextField<CryptoNetwork>(
      focusNode: networkFocusNode,
      controller: networkTextEditingController,
      label: Text(
        'transfer_network'.tr,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      menuHeight: 200,
      textStyle: theme.textTheme.bodyMedium!.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
      onSelected: (CryptoNetwork? cryptoNetwork) {
        widget.onSelect(cryptoNetwork);
      },
      width: width - (globalMargin.horizontal * 4),
      menuStyle: MenuStyle(
        shadowColor: WidgetStateProperty.all<Color>(
          theme.colorScheme.onSurface,
        ),
        backgroundColor: WidgetStateProperty.all<Color>(
          Color.alphaBlend(
            theme.colorScheme.surfaceContainerLow,
            theme.colorScheme.surface,
          ),
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: globalBorderRadius),
        ),
        elevation: WidgetStateProperty.all<double>(0),
        minimumSize: WidgetStatePropertyAll(
          Size(width - (globalMargin.horizontal * 4), 56),
        ),
      ),
      dropdownMenuEntries: widget.cryptoNetwork
          .map<DropdownMenuEntry<CryptoNetwork>>((CryptoNetwork cryptoNetwork) {
            return DropdownMenuEntry<CryptoNetwork>(
              value: cryptoNetwork,
              label: cryptoNetwork.name,
              enabled: cryptoNetwork.withdrawEnable,
            );
          })
          .toList(),
    );
  }
}
