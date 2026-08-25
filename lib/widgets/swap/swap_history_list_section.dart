// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../controllers/swap/swap_controller.dart';
import '../../models/swap/swap_history.dart';
import '../../res/iconsax.dart';
import '../common/custom_error_widget.dart';
import '../common/custom_no_item_section.dart';
import '../common/mini_custom_error_widget.dart';
import '../shimmer/base/custom_item_shimmer.dart';
import '../shimmer/base/custom_list_shimmer.dart';
import '../shimmer/order_factor_card_item_shimmer.dart';
import '/../controllers/assets_controller.dart';
import '/../controllers/routes/app_navigator.dart';
import '/../models/route/routes_name.dart';
import '/../res/assets.dart';
import '/../res/common/button_style.dart';
import '/../res/key/all_controllers_key.dart';
import 'swap_history_list_item.dart';

class SwapHistoryListSection extends StatefulWidget {
  final int? maxLength;
  final EdgeInsets? padding;

  const SwapHistoryListSection({super.key, this.maxLength, this.padding});

  @override
  State<SwapHistoryListSection> createState() => _SwapHistoryListSectionState();
}

class _SwapHistoryListSectionState extends State<SwapHistoryListSection> {
  SwapController swapController =
      Get.isRegistered<SwapController>(tag: AllControllersKey.swapControllerKey)
      ? Get.find(tag: AllControllersKey.swapControllerKey)
      : Get.put(SwapController(), tag: AllControllersKey.swapControllerKey);

  late final PagingController<int, SwapHistory> pagingController =
      swapController.createSwapHistoryPagingController(
        pageLimit: widget.maxLength,
      );

  @override
  void initState() {
    super.initState();
    if (widget.maxLength != null) {
      swapController.swapHistoryLastOrdersPagingController = pagingController;
    }
  }

  @override
  void dispose() {
    if (widget.maxLength != null &&
        identical(
          swapController.swapHistoryLastOrdersPagingController,
          pagingController,
        )) {
      swapController.swapHistoryLastOrdersPagingController = null;
    }
    pagingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () async => pagingController.refresh(),
      child: PagingListener(
        controller: pagingController,
        builder: (context, state, fetchNextPage) => PagedListView.separated(
          shrinkWrap: true,
          physics: widget.maxLength != null
              ? const NeverScrollableScrollPhysics()
              : const AlwaysScrollableScrollPhysics(),
          state: state,
          fetchNextPage: fetchNextPage,
          padding: widget.padding ?? EdgeInsets.zero,
          builderDelegate: PagedChildBuilderDelegate<SwapHistory>(
            itemBuilder: (context, swapHistory, index) {
              if (widget.maxLength != null && index + 1 > widget.maxLength!) {
                return const SizedBox.shrink();
              }

              return Column(
                children: [
                  if (index == 0 && widget.maxLength != null) ...[
                    recentOrdersTitleSection,
                  ] else ...[
                    const SizedBox(height: 16),
                  ],
                  SwapHistoryListItem(swapHistory: swapHistory),
                ],
              );
            },
            firstPageProgressIndicatorBuilder: (context) {
              return CustomListShimmer(
                listItem: const OrderFactorCardItemShimmer(),
              );
            },
            newPageProgressIndicatorBuilder: (context) {
              return const Column(
                children: [
                  SizedBox(height: 20),
                  CustomItemShimmer(item: OrderFactorCardItemShimmer()),
                ],
              );
            },
            newPageErrorIndicatorBuilder: (context) {
              return MiniCustomErrorWidget(
                onRetry: pagingController.fetchNextPage,
              );
            },
            firstPageErrorIndicatorBuilder: (context) {
              return CustomErrorWidget(
                ignoreHeightParameter: false,
                onRetry: pagingController.refresh,
              );
            },
            noItemsFoundIndicatorBuilder: (context) {
              return Column(
                children: [
                  recentOrdersTitleSection,
                  CustomNoItemSection(
                    svg: Get.find<AssetsController>(
                      tag: AllControllersKey.assetsControllerKey,
                    ).getAsset(Assets.of(context).images.svgs.emptyorders_svg),
                    text: 'no_result_found'.tr,
                  ),
                ],
              );
            },
            noMoreItemsIndicatorBuilder: (context) {
              if (widget.maxLength != null) return const SizedBox.shrink();

              return SizedBox(
                height: 50,
                child: Center(
                  child: Text(
                    'no_more_item_found'.tr,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              );
            },
          ),
          separatorBuilder: (BuildContext context, int index) {
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget get recentOrdersTitleSection {
    if (widget.maxLength == null) return const SizedBox.shrink();

    ThemeData theme = Theme.of(context);

    return Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        Row(
          children: [
            const SizedBox(width: 10),
            Text('last_swaps_transactions'.tr),
          ],
        ),
        Row(
          children: [
            IconButton(
              style: buttonStyle,
              onPressed: pagingController.refresh,
              icon: Icon(
                Iconsax.refresh_linear,
                size: 16,
                color: theme.colorScheme.primary,
              ),
            ),
            TextButton(
              style: buttonStyle,
              onPressed: () {
                AppNavigator.goNamed(
                  routeName: RoutesName.swapHistoryScreen,
                  extra: {'source': AppNavigator.getCurrentUrl()},
                );
              },
              child: Text(
                'see_all'.tr,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
