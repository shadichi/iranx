// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/swap/swap_controller.dart';
import '../../controllers/utils/text_controller.dart';
import '../../global_configs.dart';
import '../../models/route/routes_name.dart';
import '../../models/swap/swap_history.dart';
import '../../res/key/all_controllers_key.dart';
import '../../widgets/common/bottom_appbar_section.dart';
import '../../widgets/common/custom_cached_network_image.dart';
import '../../widgets/common/custom_error_widget.dart';
import '../../widgets/common/custom_scaffold.dart';
import '../../widgets/common/custom_status_section.dart';
import '../../widgets/common/row_column_item_section.dart';
import '../../widgets/shimmer/swap_history_details_shimmer.dart';

class SwapHistoryDetailsScreen extends StatefulWidget {
  final String id;
  final String? source;

  const SwapHistoryDetailsScreen({super.key, required this.id, this.source});

  @override
  State<SwapHistoryDetailsScreen> createState() =>
      _SwapHistoryDetailsScreenState();
}

class _SwapHistoryDetailsScreenState extends State<SwapHistoryDetailsScreen> {
  SwapController swapController = Get.find(
    tag: AllControllersKey.swapControllerKey,
  );

  SwapHistory? _swapHistoryDetail;

  bool isLoading = true;
  bool isFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getSwapDetails();
    });
  }

  void getSwapDetails() async {
    setState(() {
      isLoading = true;
      isFailed = false;
    });

    _swapHistoryDetail = await swapController.getSwapHistoryDetail(widget.id);

    setState(() {
      isLoading = false;
      isFailed = _swapHistoryDetail == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          AppNavigator.go(route: widget.source ?? '/${RoutesName.homeScreen}');
        }
      },
      isSafeAreaBottom: false,
      appBar: AppBar(
        forceMaterialTransparency: true,
        title: isLoading || isFailed
            ? const SizedBox()
            : Row(
                children: [
                  Text(
                    'swap_details'.tr,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      '#${TextsController().convertDigitsByLocale(_swapHistoryDetail?.referenceId ?? '')}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
        centerTitle: false,
        bottom: const BottomAppBarSection(isLoading: false, isDivider: true),
        leading: IconButton(
          onPressed: () {
            AppNavigator.go(
              route: widget.source ?? '/${RoutesName.homeScreen}',
            );
          },
          icon: const Icon(Icons.close),
        ),
      ),
      isContentLoading: isLoading,
      loadingBuilder: (context) => const SwapHistoryDetailsShimmer(),
      isContentFailed: isFailed || _swapHistoryDetail == null && true,
      errorBuilder: (context) => CustomErrorWidget(onRetry: getSwapDetails),
      onRefresh: getSwapDetails,
      bodyBuilder: (context) {
        return ListView(
          shrinkWrap: true,
          padding: globalMargin * 5,
          children: [
            const SizedBox(height: 24),
            RowColumnItemSection(
              title: 'status'.tr,
              needDivider: false,
              value: CustomStatusSection(status: _swapHistoryDetail!.state),
            ),
            const SizedBox(height: 16),
            RowColumnItemSection(
              title: 'swap_date'.tr,
              needDivider: false,
              value: Text(
                '${_swapHistoryDetail!.createdAt.toLocal().toPersianDateStr(showDayStr: true)} - ${TextsController().convertDigitsByLocale(TextsController().extractTimeFromDateTime(_swapHistoryDetail!.createdAt.toLocal()))}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.fade,
                textAlign: TextAlign.end,
              ),
            ),
            const SizedBox(height: 16),
            RowColumnItemSection(
              title: 'from'.tr,
              needDivider: false,
              value: Row(
                mainAxisSize: .min,
                children: [
                  Flexible(
                    child: Text(
                      _swapHistoryDetail!.source.faName,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                  const SizedBox(width: 8),
                  CustomCachedNetworkImage(
                    width: 24,
                    imageUrl: _swapHistoryDetail!.source.logo,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            RowColumnItemSection(
              title: 'to'.tr,
              needDivider: false,
              value: Row(
                mainAxisSize: .min,
                children: [
                  Flexible(
                    child: Text(
                      _swapHistoryDetail!.destination.faName,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                    ),
                  ),
                  const SizedBox(width: 8),
                  CustomCachedNetworkImage(
                    width: 24,
                    imageUrl: _swapHistoryDetail!.destination.logo,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            RowColumnItemSection(
              title: 'swap_volume'.tr,
              needDivider: false,
              value: Wrap(
                crossAxisAlignment: .center,
                alignment: .end,
                children: [
                  Text(
                    '${_swapHistoryDetail!.destination.token} ${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(_swapHistoryDetail!.destination.amount.toStringAsFixed(SwapController.maxDigitsAfterDot).seRagham()))}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.end,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_back,
                    size: 18,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_swapHistoryDetail!.source.token} ${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(_swapHistoryDetail!.source.amount.toStringAsFixed(SwapController.maxDigitsAfterDot).seRagham()))}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            RowColumnItemSection(
              title: 'swap_rate'.tr,
              needDivider: false,
              value: Wrap(
                crossAxisAlignment: .center,
                alignment: .end,
                children: [
                  Text(
                    '${_swapHistoryDetail!.destination.token} ${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(_swapHistoryDetail!.exchangeRate.toStringAsFixed(SwapController.maxDigitsAfterDot).seRagham()))}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.end,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.drag_handle_sharp,
                    size: 18,
                    color: theme.colorScheme.onSurface,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_swapHistoryDetail!.source.token} ${TextsController().convertDigitsByLocale('1')}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            RowColumnItemSection(
              title: 'swap_fee'.tr,
              needDivider: false,
              value: Text(
                '${_swapHistoryDetail!.source.token} ${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(_swapHistoryDetail!.fee.toStringAsFixed(SwapController.maxDigitsAfterDot).seRagham()))}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.end,
              ),
            ),
            const SizedBox(height: 16),
            RowColumnItemSection(
              title: 'payment_method'.tr,
              needDivider: false,
              value: Text(
                'wallet'.tr,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.end,
              ),
            ),
            const SizedBox(height: 16),
            RowColumnItemSection(
              title: 'transaction_id'.tr,
              needDivider: false,
              value: Text(
                TextsController().convertDigitsByLocale(
                  _swapHistoryDetail!.referenceId,
                ),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                textAlign: TextAlign.end,
              ),
              needCopy: true,
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }
}
