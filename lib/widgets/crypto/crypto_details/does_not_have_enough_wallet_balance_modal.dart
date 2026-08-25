// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../../global_configs.dart';
import '../../../models/route/routes_name.dart';
import '../../../res/common/button_style.dart';
import '/../res/enum/charge_wallet_type.dart';

class DoesNotHaveEnoughWalletBalanceModal extends StatelessWidget {
  final String? cryptoName;
  final String description;
  final String? depositAmount;

  const DoesNotHaveEnoughWalletBalanceModal({
    super.key,
    this.cryptoName,
    required this.description,
    this.depositAmount,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Padding(
      padding: globalMargin * 4,
      child: ListView(
        shrinkWrap: true,
        children: [
          const SizedBox(height: 8),
          Text(description, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              //close the modal
              AppNavigator.pop();

              if (cryptoName != null) {
                //navigate to transaction screen with the symbol
                AppNavigator.goNamed(
                  routeName: RoutesName.walletTransactionScreen,
                  queryParameters: {'symbol': cryptoName},
                  extra: {'source': AppNavigator.getCurrentUrl()},
                );
              } else {
                AppNavigator.goNamed(
                  routeName: RoutesName.depositCharge,
                  extra: {
                    'depositAmount': depositAmount,
                    'source': AppNavigator.getCurrentUrl(),
                  },
                  queryParameters: {
                    'type': ChargeWalletType.with_payment_id.name,
                  },
                );
              }
            },
            style: buttonStyle,
            child: Text('increase_balance'.tr),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
