// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/authentication/auth_controller.dart';
import '../../../controllers/crypto/discount_crypto_controller.dart';
import '../../../res/key/all_controllers_key.dart';
import '../../alert/custom_alert.dart';
import '../../common/custom_cached_network_image.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/alert/alert_type.dart';
import '/../res/common/button_style.dart';
import '/../res/enum/alert_types.dart';
import '/../res/iconsax.dart';

class DiscountCryptoCalculatorSection extends StatefulWidget {
  final Future<void> Function() reFetchCryptoScreen;

  const DiscountCryptoCalculatorSection({
    super.key,
    required this.reFetchCryptoScreen,
  });

  @override
  State<DiscountCryptoCalculatorSection> createState() =>
      _DiscountCryptoCalculatorSectionState();
}

class _DiscountCryptoCalculatorSectionState
    extends State<DiscountCryptoCalculatorSection> {
  DiscountCryptoController discountCryptoController = Get.find(
    tag: AllControllersKey.discountCryptoControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  bool needToShowTryAgainTimer = false;
  DateTime now = DateTime.now().toLocal();

  double containerHeight = 50;

  num get currencyPrice =>
      (discountCryptoController.crypto?.sellToCustomerCurrencyPrice ?? 0) /
      discountAmount;

  num get discountAmount => discountCryptoController.discountAmount;
  num get priceBeforeDiscount =>
      currencyPrice + (currencyPrice * discountAmount / 100);

  @override
  void dispose() {
    discountCryptoController.resetTimerValues();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchOrderTimeLastDay();
    });
  }

  Future<void> _fetchOrderTimeLastDay() async {
    DateTime? lastOrderTime = await discountCryptoController
        .getOrderTimeInLastDay();

    if (lastOrderTime == null) return;

    // Convert the fetched time to local timezone
    DateTime local = lastOrderTime.toLocal();

    // Calculate the target time for tomorrow by adding 1 day to the local time
    discountCryptoController.targetTomorrowTime.value = local.add(
      const Duration(days: 1),
    );

    // Calculate the 'try again' time by adding 30 minutes to the local time
    discountCryptoController.tryAgainTime = local.add(
      Duration(minutes: DiscountCryptoController.defaultRetryTimeMinutes),
    );

    // Show 30 minute alert if the 'try again' time is after now
    if (discountCryptoController.tryAgainTime?.isAfter(now) ?? false) {
      setState(() => needToShowTryAgainTimer = true);
    }

    // Start timer for buy time in next day
    discountCryptoController.startTimer();

    // update UI
    setState(() {});
  }

  Widget get cryptoCoinBoxSection {
    ThemeData theme = Theme.of(context);

    return Container(
      height: containerHeight,
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius * 1.5,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      padding: globalMargin * 4,
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                CustomCachedNetworkImage(
                  width: 24,
                  imageUrl: discountCryptoController.crypto?.imageUrl ?? '',
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    discountCryptoController.crypto?.nameFa ?? '',
                    style: theme.textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: containerHeight,
            width: 1,
            color: theme.colorScheme.outlineVariant,
          ),
          Expanded(
            child: Text(
              textDirection: TextDirection.ltr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              '${TextsController().convertDigitsByLocale(discountCryptoController.discountAmount.toStringAsFixed(0))} ${discountCryptoController.crypto?.symbol ?? ''} ',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w300,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget get tomanPriceBoxSection {
    ThemeData theme = Theme.of(context);

    return Container(
      height: containerHeight,
      decoration: BoxDecoration(
        borderRadius: globalBorderRadius * 1.5,
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      padding: globalMargin * 4,
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: globalBorderRadius * 25,
                  ),
                  child: Padding(
                    padding: globalMarginAll,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            'toman'.tr,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.surface,
                              fontSize: 8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'amount_to_toman'.tr,
                    maxLines: 1,
                    style: theme.textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: containerHeight,
            width: 1,
            color: theme.colorScheme.outlineVariant,
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    maxLines: 1,
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    TextsController().convertDigitsByLocale(
                      (discountCryptoController
                                  .crypto
                                  ?.sellToCustomerCurrencyPrice ??
                              0)
                          .toStringAsFixed(0)
                          .seRagham(),
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w300,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.colorScheme.error),
                    borderRadius: globalBorderRadius * 5,
                  ),
                  padding: globalMarginAll,
                  child: Text(
                    ' ${TextsController().convertDigitsByLocale(discountCryptoController.discountAmount.toStringAsFixed(0))}٪ ',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget get oneCryptoPriceSection {
    ThemeData theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '${TextsController().convertDigitsByLocale('1')} ${discountCryptoController.crypto?.nameFa ?? ''}',
          style: theme.textTheme.bodySmall,
        ),
        Expanded(
          child: RichText(
            textAlign: TextAlign.end,
            text: TextSpan(
              children: [
                TextSpan(
                  text: TextsController().convertDigitsByLocale(
                    discountCryptoController.priceBeforeDiscount
                        .toStringAsFixed(0)
                        .toToman()
                        .seRagham(),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w300,
                    color: theme.colorScheme.outline,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                TextSpan(
                  text:
                      '  ${TextsController().convertDigitsByLocale(discountCryptoController.currencyPrice.toStringAsFixed(0).toToman().seRagham())}  ',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w300,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                TextSpan(
                  text: 'toman'.tr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w300,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget get buttonSection {
    ThemeData theme = Theme.of(context);
    bool isTimerZero = discountCryptoController.remainingTime != Duration.zero;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Obx(
                () => FilledButton(
                  style: isTimerZero
                      ? buttonStyle.copyWith(
                          backgroundColor: WidgetStatePropertyAll(
                            theme.colorScheme.secondaryContainer,
                          ),
                        )
                      : buttonStyle,
                  onPressed:
                      isTimerZero ||
                          discountCryptoController.saveOrderLoading.value
                      ? null
                      : () {
                          if (authController.isAuth) {
                            discountCryptoController.navigateToInvoiceScreen();
                          } else {
                            authController.navigateToAuthScreen(
                              context: context,
                              actionOnCloseLogin: (_) =>
                                  widget.reFetchCryptoScreen(),
                            );
                          }
                        },
                  child: Obx(() {
                    // By reading ticker value, this widget rebuilds every second
                    int _ = discountCryptoController.ticker.value;

                    return Text(
                      !authController.isAuth
                          ? 'login_to_account'.tr
                          : isTimerZero
                          ? 'buy_until_time'.trParams({
                              'time': TextsController().formatDurationAsHms(
                                discountCryptoController.remainingTime,
                              ),
                            })
                          : 'buy'.tr,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                        color: isTimerZero
                            ? theme.colorScheme.onSecondaryContainer
                            : theme.colorScheme.onPrimary,
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
        if (needToShowTryAgainTimer) ...[
          const SizedBox(height: 12),
          CustomAlert(
            alertType: AlertType(
              type: AlertTypes.warning,
              alertTitle: 'notification'.tr,
              alertDesc: 'if_unsuccessful_please_try_again'.tr,
              button: null,
            ),
            needTitle: false,
            needIcon: true,
            isDismissible: false,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: globalBorderRadius * 2,
            color: theme.colorScheme.surfaceContainerLowest,
          ),
          child: Padding(
            padding: globalMargin * 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [Text('buy'.tr, style: theme.textTheme.titleSmall)],
                ),
                const SizedBox(height: 8),
                cryptoCoinBoxSection,
                const SizedBox(height: 16),
                Icon(
                  size: 32,
                  Iconsax.arrange_circle_linear,
                  color: theme.colorScheme.outline,
                ),
                const SizedBox(height: 16),
                tomanPriceBoxSection,
                const SizedBox(height: 14),
                oneCryptoPriceSection,
                const SizedBox(height: 24),
                buttonSection,
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
