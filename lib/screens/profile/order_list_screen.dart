// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../widgets/common/mini_custom_error_widget.dart';
import '/../controllers/profile/order_controller.dart';
import '/../global_configs.dart';
import '/../models/profile/order/order_item.dart';
import '/../models/route/routes_name.dart';
import '/../res/assets.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_no_item_section.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/profile/order/order_card_widget.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';
import '/../widgets/shimmer/base/custom_list_shimmer.dart';
import '/../widgets/shimmer/order_factor_card_item_shimmer.dart';

class OrderListScreen extends StatefulWidget {
  final String? source;

  const OrderListScreen({super.key, this.source});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  OrderController orderController = Get.find(
    tag: AllControllersKey.ordersControllerKey,
  );

  PagingController<int, OrderItem> get _pagingController =>
      orderController.ordersPagingController;

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return CustomScaffold(
      appBarText: 'exchange_report'.tr,
      appBarCenterTitle: false,
      appBarBackButtonTap: () {
        AppNavigator.go(route: widget.source ?? '/${RoutesName.profileScreen}');
      },
      appBarBottomDivider: true,
      isSafeAreaBottom: false,
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.05),
      padding: globalMargin * 4,
      onRefresh: () => _pagingController.refresh(),
      bodyBuilder: (context) => PagingListener(
        controller: _pagingController,
        builder: (context, state, fetchNextPage) => PagedListView.separated(
          shrinkWrap: true,
          physics: const AlwaysScrollableScrollPhysics(),
          state: state,
          fetchNextPage: fetchNextPage,
          builderDelegate: PagedChildBuilderDelegate<OrderItem>(
            itemBuilder: (context, orderItem, index) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (index == 0) const SizedBox(height: 16),
                  InkWell(
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    onTap: () {
                      AppNavigator.goNamed(
                        routeName: RoutesName.orderDetailsScreen,
                        pathParameters: {'orderId': orderItem.id},
                      );
                    },
                    child: OrderCardWidget(orderItem: orderItem),
                  ),
                ],
              );
            },
            firstPageProgressIndicatorBuilder: (context) {
              return CustomListShimmer(
                padding: const EdgeInsets.only(top: 16),
                listItem: const OrderFactorCardItemShimmer(),
              );
            },
            newPageProgressIndicatorBuilder: (context) {
              return const CustomItemShimmer(
                item: OrderFactorCardItemShimmer(),
              );
            },
            newPageErrorIndicatorBuilder: (context) {
              return MiniCustomErrorWidget(
                onRetry: _pagingController.fetchNextPage,
              );
            },
            firstPageErrorIndicatorBuilder: (context) {
              return CustomErrorWidget(
                onRetry: () => _pagingController.refresh(),
              );
            },
            noItemsFoundIndicatorBuilder: (context) {
              return CustomNoItemSection(
                svg: Get.find<AssetsController>(
                  tag: AllControllersKey.assetsControllerKey,
                ).getAsset(Assets.of(context).images.svgs.emptyorders_svg),
                text: 'no_order_found'.tr,
              );
            },
            noMoreItemsIndicatorBuilder: (context) {
              return Text(
                'no_more_order_found'.tr,
                textAlign: .center,
                style: theme.textTheme.bodyMedium,
              );
            },
          ),
          separatorBuilder: (context, index) {
            return const SizedBox(height: 10);
          },
        ),
      ),
    );
  }
}
