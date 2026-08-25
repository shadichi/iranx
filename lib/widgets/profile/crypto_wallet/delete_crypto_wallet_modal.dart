// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '/../global_configs.dart';
import '/../res/common/button_style.dart';

class DeleteCryptoWalletModal extends StatefulWidget {
  final Future<void> Function() deleteWallet;

  const DeleteCryptoWalletModal({super.key, required this.deleteWallet});

  @override
  State<DeleteCryptoWalletModal> createState() =>
      _DeleteCryptoWalletModalState();
}

class _DeleteCryptoWalletModalState extends State<DeleteCryptoWalletModal> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Padding(
      padding: globalMargin * 4,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'delete_wallet'.tr,
            style: theme.textTheme.bodyLarge?.copyWith(),
          ),
          const SizedBox(height: 15),
          Text(
            'sure_you_want_to_delete_wallet'.tr,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: buttonStyle,
                  onPressed: () {
                    AppNavigator.pop();
                  },
                  child: Text('refuse'.tr),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: OutlinedButton(
                  style: buttonStyle.copyWith(
                    side: WidgetStateProperty.all<BorderSide>(
                      BorderSide(color: theme.colorScheme.primary),
                    ),
                  ),
                  onPressed: () async {
                    await widget.deleteWallet();

                    AppNavigator.pop();
                  },
                  child: Text('yes'.tr),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
