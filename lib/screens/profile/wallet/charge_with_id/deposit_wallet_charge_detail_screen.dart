// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../../controllers/utils/status_controller.dart';
import '../../../../controllers/utils/text_controller.dart';
import '../../../../models/status.dart';
import '../../../../res/enum/status_types.dart';
import '../../../../res/key/all_controllers_key.dart';
import '../../../../widgets/common/custom_status_section.dart';
import '../../../../widgets/wallet/deposit/deposit_box_section.dart';
import '../../../../widgets/wallet/deposit/deposit_wallet_charger_description_section.dart';
import '../../../../widgets/wallet/deposit/deposit_with_id_warning_section.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../global_configs.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/row_column_item_section.dart';

class DepositWalletChargeDetailScreen extends StatefulWidget {
  final String? paymentAmount;

  const DepositWalletChargeDetailScreen({super.key, this.paymentAmount});

  @override
  State<DepositWalletChargeDetailScreen> createState() =>
      _DepositWalletChargeDetailScreenState();
}

class _DepositWalletChargeDetailScreenState
    extends State<DepositWalletChargeDetailScreen> {
  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  //return status deposit base on new status finder
  Status checkDepositStatus() {
    switch (walletController.depositWalletCharge?.isVerified) {
      case null:
        return StatusController().statusFinder(StatusFlags.waiting_to_pay.name);
      case true:
        return StatusController().statusFinder(StatusFlags.payed.name);
      case false:
        return StatusController().statusFinder(StatusFlags.expired_score.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    bool isChargeWithId =
        walletController.depositWalletCharge?.payId != null &&
        (walletController.depositWalletCharge?.payId.isNotEmpty ?? false);

    return CustomScaffold(
      appBarText: isChargeWithId ? 'charge_with_id'.tr : 'charge_without_id'.tr,
      appBarCenterTitle: true,
      appBarBottomDivider: true,
      bodyBuilder: (context) => Padding(
        padding: globalMargin * 5,
        child: ListView(
          shrinkWrap: true,
          children: [
            const DepositWalletChargerDescriptionSection(),
            DepositBoxSection(
              title: 'source_account_information'.tr,
              values: [
                const SizedBox(height: 16),
                RowColumnItemSection(
                  title: 'source_account_number'.tr,
                  value: Text(
                    TextsController().convertDigitsByLocale(
                      'IR${walletController.depositWalletCharge?.userShebaNumber ?? ""}',
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                if (widget.paymentAmount != null) ...[
                  const SizedBox(height: 16),
                  RowColumnItemSection(
                    needDivider: false,
                    title: 'payment_amount'.tr,
                    value: Text(
                      '${TextsController().convertDigitsByLocale((widget.paymentAmount ?? '0').seRagham())} ${'toman'.tr} ',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    needCopy: true,
                    contentToCopy: widget.paymentAmount ?? '',
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
            const SizedBox(height: 16),
            DepositBoxSection(
              title: 'destination_account_information'.tr,
              values: [
                RowColumnItemSection(
                  title: 'name_of_the_account_holder'.tr,
                  value: Text(
                    'paliz_inc'.tr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                RowColumnItemSection(
                  title: 'bank'.tr,
                  value: Text(
                    walletController.depositWalletCharge?.bankName ?? "",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                RowColumnItemSection(
                  title: 'sheba_number'.tr,
                  value: Text(
                    TextsController().convertDigitsByLocale(
                      walletController.depositWalletCharge?.cardNumber ?? "",
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  needCopy: true,
                  contentToCopy:
                      walletController.depositWalletCharge?.cardNumber ?? "",
                ),
                const SizedBox(height: 16),
                if (isChargeWithId) ...[
                  RowColumnItemSection(
                    title: 'deposit_id'.tr,
                    value: Text(
                      TextsController().convertDigitsByLocale(
                        walletController.depositWalletCharge?.payId ?? "",
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    needCopy: true,
                    contentToCopy:
                        walletController.depositWalletCharge?.payId ?? "",
                  ),
                  const SizedBox(height: 16),
                ],
                RowColumnItemSection(
                  title: 'account_number'.tr,
                  value: Text(
                    TextsController().convertDigitsByLocale(
                      walletController.depositWalletCharge?.accountNumber ?? "",
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  needCopy: true,
                  contentToCopy:
                      walletController.depositWalletCharge?.accountNumber ?? "",
                ),
                //status section
                Column(
                  children: [
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'payment_status'.tr,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                        CustomStatusSection(status: checkDepositStatus()),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ],
            ),
            const DepositWithIdWarningSection(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
