// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/authentication/auth_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../models/route/routes_name.dart';
import '../../res/common/button_style.dart';
import '../../res/iconsax.dart';
import '../../widgets/shimmer/button_shimmer.dart';
import '/../controllers/crypto/crypto_calculator_controller.dart';
import '/../controllers/profile/order_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/profile/order/order.dart';
import '/../res/assets.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/enum/status_types.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/bottom_appbar_section.dart';
import '/../widgets/common/custom_cached_network_image.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/row_column_item_section.dart';
import '/../widgets/common/snack_bars.dart';
import '/../widgets/profile/order/custom_order_status_indicator.dart';
import '/../widgets/profile/order/factor_order_item.dart';
import '/../widgets/shimmer/order_details_shimmer.dart';
import '/../widgets/support/full_screen_image_slider_screen.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({required this.orderId, super.key});

  final String orderId;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  Order? order;
  bool isLoading = true;
  bool isRefunding = false;

  OrderController orderController = Get.find(
    tag: AllControllersKey.ordersControllerKey,
  );
  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) async => await fetchOrderDetails(),
    );
  }

  Future<void> fetchOrderDetails() async {
    setState(() {
      isLoading = true;
    });
    order = await orderController.getOrderDetails(widget.orderId);
    if (order == null) {
      showSnackBar(
        title: 'error'.tr,
        message: orderController.apiMessage,
        type: SnackBarType.fail,
      );
    } else {
      if (mounted) {
        // Show User Information modal if user is new
        authController.showModalUpdateInformation(
          order: order,
          context: context,
        );
      }
    }
    setState(() {
      isLoading = false;
    });
  }

  /// Refund order bottom sheet and logic
  Future<void> _cancelOrderRequest() async {
    setState(() => isRefunding = true);

    // send cancel order request
    final isSuccess = await orderController.cancelOrder(widget.orderId);
    if (isSuccess) {
      showSnackBar(
        title: 'success'.tr,
        message: 'order_refunded_successfully'.tr,
        type: SnackBarType.success,
      );
      // refresh order details
      await fetchOrderDetails();
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: orderController.apiMessage,
        type: SnackBarType.fail,
      );
    }

    // reset loading state
    setState(() => isRefunding = false);
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        title: isLoading || order == null
            ? const SizedBox()
            : Row(
                children: [
                  Text(
                    'order_details'.tr,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '#${TextsController().convertDigitsByLocale(order?.displayId ?? '0')}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
        centerTitle: false,
        bottom: BottomAppBarSection(isLoading: isRefunding, isDivider: true),
        leading: IconButton(
          onPressed: () => AppNavigator.pop(),
          icon: const Icon(Icons.close),
        ),
      ),
      isContentLoading: isLoading,
      bottomSheetLoadingBuilder: (context) => const ButtonShimmer(),
      loadingBuilder: (context) => const OrderDetailsShimmer(),
      isContentFailed: order == null && !isLoading,
      errorBuilder: (context) => CustomErrorWidget(onRetry: fetchOrderDetails),
      onRefresh: fetchOrderDetails,
      bottomSheet: bottomSheetBuilder,
      bottomSheetNeedFullWidth: true,
      bodyBuilder: (context) {
        return ListView(
          shrinkWrap: true,
          padding: globalMargin * 5,
          children: [
            const SizedBox(height: 12),
            // order status
            CustomOrderStatusIndicator(
              statuses: order!.statuses,
              activeStatusIndex: order!.activeStatusIndex.toInt(),
            ),
            const SizedBox(height: 12),

            // club score
            if (order!.clubScore != 0)
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.05),
                  borderRadius: globalBorderRadius,
                ),
                child: Padding(
                  padding: symmetricMargin * 5,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'score_of_this_order'.tr,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            TextsController().convertDigitsByLocale(
                              order!.clubScore.toString(),
                            ),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(
                            height: 20,
                            width: 20,
                            child: SvgPicture.asset(
                              Get.find<AssetsController>(
                                tag: AllControllersKey.assetsControllerKey,
                              ).getAsset(
                                Assets.of(
                                  context,
                                ).images.svgs.customerclublogo_svg,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 20),
            // order details
            Text(
              'order_details'.tr,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 20),
            RowColumnItemSection(
              title: 'order_date'.tr,
              needDivider: false,
              value: Text(
                '${order!.createdAt.toLocal().toPersianDateStr(showDayStr: true)} - ${TextsController().convertDigitsByLocale(TextsController().extractTimeFromDateTime(order!.createdAt.toLocal()))}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.fade,
                textAlign: TextAlign.end,
              ),
            ),
            const SizedBox(height: 10),
            RowColumnItemSection(
              title: 'order_type'.tr,
              needDivider: false,
              value: Text(
                order!.type.tr,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.fade,
                textAlign: TextAlign.end,
              ),
            ),
            const SizedBox(height: 10),
            // Crypto Order details
            if (order!.productSymbol != null) ...[
              RowColumnItemSection(
                title: 'symbol'.tr,
                needDivider: false,
                value: Text(
                  order!.productSymbol ?? '',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (order!.productNetworkName != null) ...[
              RowColumnItemSection(
                title: 'transmission_network'.tr,
                needDivider: false,
                value: Text(
                  order!.productNetworkName ?? '',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (order!.walletAddress != null) ...[
              RowColumnItemSection(
                title: 'your_wallet_address'.tr,
                needDivider: false,
                needColumn:
                    order!.walletAddress !=
                    CryptoCalculatorController.custodialSlug,
                needCopy:
                    order!.walletAddress !=
                    CryptoCalculatorController.custodialSlug,
                contentToCopy: order!.walletAddress?.tr ?? '',
                value: Text(
                  order!.walletAddress?.tr ?? '',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.fade,
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(height: 10),
            ],

            if (order!.transactionId != null) ...[
              RowColumnItemSection(
                title: 'transaction_id'.tr,
                needDivider: false,
                needColumn: true,
                needCopy: true,
                contentToCopy: order!.transactionId ?? "",
                value: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Directionality(
                      textDirection: TextsController()
                          .getReverseDirectionByLocale(),
                      child: Expanded(
                        child: Text(
                          order!.transactionId ?? "",
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: theme.colorScheme.onSurface,
                            overflow: TextOverflow.ellipsis,
                          ),
                          maxLines: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (order?.walletAddress != 'custodial' &&
                order!.confirmTransactionLink != null) ...[
              RowColumnItemSection(
                title: 'confirm_transaction_link'.tr,
                needDivider: false,
                needColumn: true,
                needCopy: true,
                contentToCopy: order!.confirmTransactionLink ?? '',
                value: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        order!.confirmTransactionLink ?? '',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.fade,
                        textAlign: TextAlign.end,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            //for other products rather than crypto the priceInfo set to 1
            if (order!.quantity == 1) ...[
              RowColumnItemSection(
                title: 'price'.tr,
                needDivider: false,
                value: Text(
                  "${TextsController().convertDigitsByLocale(order!.productPrice.toString())} ${order!.currencyLabel}",
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(height: 10),
              RowColumnItemSection(
                title: 'exchange_price'.tr,
                needDivider: false,
                value: Text(
                  "${TextsController().convertDigitsByLocale(order!.currencyPrice.toString().toToman().seRagham())} ${"toman".tr}",
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(height: 10),
              if (order!.discountPrice != 0) ...[
                RowColumnItemSection(
                  title: 'discount'.tr,
                  needDivider: false,
                  value: Text(
                    "${TextsController().convertDigitsByLocale(order!.discountPrice.toStringAsFixed(0).toToman().seRagham())} ${"toman".tr}",
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    textAlign: TextAlign.end,
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ] else ...[
              //مقدار سفارش
              RowColumnItemSection(
                title: 'order_amount'.tr,
                needDivider: false,
                value: Text(
                  "${order!.productSymbol} ${TextsController().convertDigitsByLocale(order!.quantity.toString())}",
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(height: 10),

              // // price at the time of order
              // RowColumnItemSection(
              //   title: 'product_price_at_the_time_of_order'.tr,
              //   needDivider: false,
              //   value: Text(
              //     "${TextsController().convertDigitsByLocale(order!.productPrice.toString().seRagham())} ${order!.currencyLabel}",
              //     style: theme.textTheme.labelLarge?.copyWith(
              //       color: theme.colorScheme.onSurface,
              //     ),
              //     maxLines: 1,
              //     overflow: TextOverflow.fade,
              //     textAlign: TextAlign.end,
              //   ),
              // ),
              // const SizedBox(height: 10),
              // currency price at the time of order
              RowColumnItemSection(
                title: 'currency_rate'.trParams({
                  'crypto': order?.productName ?? '',
                }),
                needDivider: false,
                value: Text(
                  "${TextsController().convertDigitsByLocale((order!.currencyPrice * order!.productPrice).toString().toToman().seRagham())} ${"toman".tr}",
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(height: 10),

              //discount
              if (order!.discountPrice != 0) ...[
                RowColumnItemSection(
                  title: 'discount'.tr,
                  needDivider: false,
                  value: Text(
                    "${TextsController().convertDigitsByLocale(order!.discountPrice.toStringAsFixed(0).toToman().seRagham())} ${"toman".tr}",
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    textAlign: TextAlign.end,
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],

            // interchange wage
            if (order!.wage != 0) ...[
              RowColumnItemSection(
                title: 'interchange_wage'.tr,
                needDivider: false,
                value: Text(
                  "${TextsController().convertDigitsByLocale(order!.wage.toString().toToman().seRagham())} ${"toman".tr}",
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(height: 10),
            ],

            // found the first non zero wage in factors and show if there
            if ((order?.factors
                        .firstWhereOrNull(
                          (factor) => factor.gatewayPayWage != 0,
                        )
                        ?.gatewayPayWage ??
                    0) !=
                0) ...[
              // bank wage
              RowColumnItemSection(
                title: 'bank_wage'.tr,
                needDivider: false,
                value: Text(
                  "${TextsController().convertDigitsByLocale((order?.factors.firstWhereOrNull((factor) => factor.gatewayPayWage != 0)?.gatewayPayWage).toString().toToman().seRagham())} ${"toman".tr}",
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.fade,
                  textAlign: TextAlign.end,
                ),
              ),
              const SizedBox(height: 10),
            ],

            RowColumnItemSection(
              title: 'total_cost'.tr,
              needDivider: false,
              value: Text(
                "${TextsController().convertDigitsByLocale(order!.totalPrice.toString().toToman().seRagham())} ${"toman".tr}",
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.fade,
                textAlign: TextAlign.end,
              ),
            ),
            const SizedBox(height: 28),
            // factor details
            if (order!.factors.isNotEmpty) ...[
              Text(
                'payments'.tr,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 20),
              ListView.separated(
                itemCount: order!.factors.length,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  return FactorOrderItem(
                    factor: order!.factors[index],
                    isManually: order!.factors[index].isManual,
                    //if deposit factor payed should remove payment button
                    onPaymentFinished: (value) async {
                      await fetchOrderDetails();
                    },
                    onTap:
                        order!.factors[index].method == 'deposit' &&
                            order!.factors[index].status.status !=
                                StatusFlags.payed
                        ? () {
                            //TODO : here must navigate to deposit
                          }
                        : order!.factors[index].isManual &&
                              order!.factors[index].status.status ==
                                  StatusFlags.waiting_to_pay
                        ? () {}
                        : null,
                  );
                },
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 12),
            if (order!.operatorDescriptionForCustomer != null ||
                order!.mediaUrls.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'attachments'.tr,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  if (order!.operatorDescriptionForCustomer != null)
                    InkWell(
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      onTap: () {
                        TextsController().copyTextToClipboard(
                          order!.operatorDescriptionForCustomer ?? '',
                          context: context,
                        );
                      },
                      child: Icon(
                        Iconsax.copy_linear,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 10),
            //show operatorDescriptionForCustomer if not null
            if (order!.operatorDescriptionForCustomer != null)
              InkWell(
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                onLongPress: () {
                  TextsController().copyTextToClipboard(
                    order!.operatorDescriptionForCustomer ?? '',
                    context: context,
                  );
                },
                child: Text(
                  TextsController().htmlParser(
                    order!.operatorDescriptionForCustomer ?? '',
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            //show medias image list if not empty
            if (order!.mediaUrls.isNotEmpty) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: ListView.separated(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  itemCount: order!.mediaUrls.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    return InkWell(
                      borderRadius: globalBorderRadius * 2,
                      onTap: () {
                        AppNavigator.push(
                          id: RoutesName.fullImageSliderScreen,
                          page: FullScreenImageSliderScreen(
                            imageUrls: order!.mediaUrls
                                .map((e) => (e, false))
                                .toList(),
                            currentActiveIndex: index,
                            orderDisplayID: order!.displayId,
                          ),
                          withTransition: true,
                        );
                      },
                      child: SizedBox(
                        width: 120,
                        height: 120,
                        child: Hero(
                          tag: 'orderMediaImageHero$index',
                          child: Container(
                            height: 46,
                            width: 46,
                            clipBehavior: Clip.hardEdge,
                            decoration: BoxDecoration(
                              borderRadius: globalBorderRadius * 2,
                            ),
                            child: CustomCachedNetworkImage(
                              imageUrl: order!.mediaUrls[index],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],
            const SizedBox(height: 120),
          ],
        );
      },
    );
  }

  Widget? get bottomSheetBuilder {
    final isOrderRefundable = order?.isRefundable ?? false;

    if (!isOrderRefundable) {
      return null;
    }

    return FilledButton(
      onPressed: isRefunding ? null : _cancelOrderRequest,
      style: buttonStyle,
      child: Text('cancel_order'.tr),
    );
  }
}
