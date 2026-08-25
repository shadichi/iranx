// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../../models/route/routes_name.dart';
import '../../common/snack_bars.dart';
import '../../common/spin_kit_three_bounce.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../controllers/utils/web_url_launcher_controller.dart';
import '/../global_configs.dart';
import '/../models/wallet/transaction/wallet_transaction.dart';
import '/../models/wallet/transaction/wallet_transaction_type.dart';
import '/../res/common/button_style.dart';
import '/../res/common/color_scheme_finder.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';
import '/../screens/profile/wallet/charge_with_id/deposit_wallet_charge_detail_screen.dart';
import '/../widgets/common/custom_status_section.dart';

class WalletTransactionListItem extends StatefulWidget {
  final VoidCallback? onPaymentTap;
  final WalletTransaction walletTransaction;

  const WalletTransactionListItem({
    super.key,
    required this.onPaymentTap,
    required this.walletTransaction,
  });

  @override
  State<WalletTransactionListItem> createState() =>
      _WalletTransactionListItemState();
}

class _WalletTransactionListItemState extends State<WalletTransactionListItem> {
  WalletController walletController = Get.find(
    tag: AllControllersKey.walletControllerKey,
  );

  bool isDetailsLoading = false;

  @override
  void initState() {
    initialValues();
    super.initState();
  }

  String orderType = '';
  String createDateAndTime = '';
  String createDayStr = '';

  void initialValues() {
    orderType = '-';
    createDateAndTime = widget.walletTransaction.createdAt
        .toLocal()
        .toPersianDate(showTime: true, timeSeprator: " | ");

    createDayStr = NumberUtility.getPersianDayLetter(
      widget.walletTransaction.createdAt.weekday.toString(),
    );

    orderType = getWalletTransactionString(
      widget.walletTransaction.type,
    ).toLowerCase().tr;
  }

  Future<void> getWalletTransactionDetails({String paymentAmount = ''}) async {
    setState(() {
      isDetailsLoading = true;
    });
    if (widget.walletTransaction.factorId == null) return;

    bool result = await walletController.getWalletTransactionDetails(
      widget.walletTransaction.factorId!,
    );

    if (result) {
      //here paymentAmount is Rail and need to become Toman and sent to deposit wallet charge detail
      AppNavigator.push(
        id: RoutesName.depositWalletChargeDetailScreen,
        page: DepositWalletChargeDetailScreen(
          paymentAmount: paymentAmount.toToman(),
        ),
      );
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: 'error_occurred'.tr,
        type: SnackBarType.fail,
      );
    }

    setState(() {
      isDetailsLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: globalBorderRadius * 2,
        border: Border.all(
          width: 1.5,
          color: ColorSchemeFinder()
              .customColorsFinder()
              .secondaryContainerVariant!,
        ),
      ),
      padding: globalMargin * 4,
      margin: globalMargin * 4,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.walletTransaction.displayId != null) ...[
                    Text(
                      "#${TextsController().convertDigitsByLocale(widget.walletTransaction.displayId.toString())}",
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 2),
                  ],
                  Text(
                    "$createDayStr $createDateAndTime",
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: theme.colorScheme.outline,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              CustomStatusSection(status: widget.walletTransaction.status),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                (widget.walletTransaction.type ==
                            WalletTransactionType.cryptoSell ||
                        widget.walletTransaction.type ==
                            WalletTransactionType.walletCharge ||
                        widget.walletTransaction.type ==
                            WalletTransactionType.cryptoDeposit)
                    ? Iconsax.money_recive_linear
                    : Iconsax.money_send_linear,
                size: 20,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(width: 8),
              Text(
                /// its a wallet withdrawal if the product name is null and sell to iranicard
                (widget.walletTransaction.type ==
                            WalletTransactionType.sellToIraniCard &&
                        widget.walletTransaction.productName == null)
                    ? 'retrieve_from_wallet'.tr
                    : orderType,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (widget.walletTransaction.productName != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.walletTransaction.productName ?? "",
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (widget.walletTransaction.description != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.walletTransaction.description ?? "",
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 8),
          Divider(
            color: ColorSchemeFinder()
                .customColorsFinder()
                .secondaryContainerVariant,
            thickness: 1,
            height: 0,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${'value'.tr} $orderType: ${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros((widget.walletTransaction.symbol == WalletController.rialSymbol ? (widget.walletTransaction.price ?? widget.walletTransaction.amount)!.toToman() : (widget.walletTransaction.price ?? widget.walletTransaction.amount)!.toString()).seRagham()))} ${widget.walletTransaction.price != null ? 'toman'.tr : widget.walletTransaction.symbol}',
                style: theme.textTheme.labelMedium!.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              // navigate to swap details
              if (widget.walletTransaction.type ==
                      WalletTransactionType.swapDeposit ||
                  widget.walletTransaction.type ==
                      WalletTransactionType.swapWithdraw) ...[
                Row(
                  mainAxisAlignment: .end,
                  children: [
                    InkWell(
                      borderRadius: globalBorderRadius * 2,
                      onTap: widget.walletTransaction.traceCode == null
                          ? null
                          : () {
                              AppNavigator.goNamed(
                                routeName: RoutesName.swapHistoryDetailsScreen,
                                extra: {'source': AppNavigator.getCurrentUrl()},
                                pathParameters: {
                                  'id':
                                      widget.walletTransaction.traceCode ?? '',
                                },
                              );
                            },
                      child: Padding(
                        padding: symmetricMargin,
                        child: Text(
                          'details'.tr,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ]
              //show wallet details when charge wallet and status is waiting_to_pay
              else if (widget.walletTransaction.type ==
                      WalletTransactionType.walletCharge &&
                  widget.walletTransaction.status.status.name ==
                      'waiting_to_pay' &&
                  widget.walletTransaction.price != null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    isDetailsLoading
                        ? SpinKitThreeBounce(
                            color: theme.colorScheme.primary,
                            size: 14,
                          )
                        : InkWell(
                            onTap: () async =>
                                await getWalletTransactionDetails(
                                  paymentAmount:
                                      widget.walletTransaction.price
                                          ?.toString() ??
                                      '',
                                ),
                            child: Row(
                              children: [
                                Text(
                                  'details'.tr,
                                  style: theme.textTheme.labelLarge!.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Icon(
                                  Iconsax.arrow_left_2_linear,
                                  size: 14,
                                  color: theme.colorScheme.primary,
                                ),
                              ],
                            ),
                          ),
                  ],
                ),
              ],
            ],
          ),
          //add trance code of the transaction in crypto wallet transactions if there
          if (widget.walletTransaction.txId != null) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${'confirm_transaction_link'.tr} :',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: InkWell(
                    onTap: () {
                      if (widget.walletTransaction.exploreUrl != null) {
                        WebUrlLauncherController().launchUrlByPlatForm(
                          url: widget.walletTransaction.exploreUrl ?? "",
                        );
                      }
                    },
                    borderRadius: globalBorderRadius,
                    child: Text(
                      widget.walletTransaction.txId ?? "",
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                      textAlign: TextAlign.end,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (widget.walletTransaction.status.status.name == 'waiting_to_pay' &&
              (widget.walletTransaction.walletInfoStatus != null &&
                  widget.walletTransaction.walletInfoStatus == 'otp')) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: buttonStyle,
                    onPressed: widget.walletTransaction.factorId == null
                        ? null
                        : widget.onPaymentTap,
                    child: Text(
                      "confirm_and_pay".tr,
                      style: theme.textTheme.labelLarge!.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
