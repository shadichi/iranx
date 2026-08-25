// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../res/key/all_controllers_key.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/iconsax.dart';

class MoreThanGatewayLimitAlert extends StatelessWidget {
  const MoreThanGatewayLimitAlert({super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    WalletController walletController = Get.find(
      tag: AllControllersKey.walletControllerKey,
    );

    return AnimatedContainer(
      width: width,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: globalMargin * 4,
      child: Column(
        children: [
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Iconsax.warning_2_linear, color: theme.colorScheme.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  TextsController().convertDigitsByLocale(
                    "more_than_gateway_limit_alert".trParams({
                      'limit': (walletController.maxPaymentByGateway / 10000000)
                          .toStringAsFixed(0)
                          .seRagham(),
                    }),
                  ),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
