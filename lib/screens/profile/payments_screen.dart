// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/profile/profile_controller.dart';
import '../../models/payment.dart';
import '../../res/assets.dart';
import '../../res/key/all_controllers_key.dart';
import '../../widgets/common/custom_error_widget.dart';
import '../../widgets/common/custom_no_item_section.dart';
import '../../widgets/common/custom_scaffold.dart';
import '../../widgets/common/mini_custom_error_widget.dart';
import '../../widgets/profile/payment/payment_item.dart';
import '../../widgets/shimmer/base/custom_item_shimmer.dart';
import '../../widgets/shimmer/base/custom_list_shimmer.dart';
import '/../global_configs.dart';
import '/../widgets/shimmer/order_factor_card_item_shimmer.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  ProfileController profileController = Get.find(
    tag: AllControllersKey.profileControllerKey,
  );

  PagingController<int, Payment> get _pagingController =>
      profileController.paymentsPagingController;

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBarText: 'transactions'.tr,
      appBarTextStyle: theme.textTheme.titleMedium?.copyWith(
        color: theme.colorScheme.onSurface,
      ),
      appBarCenterTitle: false,
      appBarBottomDivider: true,
      isSafeAreaBottom: false,
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.03),
      onRefresh: () => _pagingController.refresh(),
      bodyBuilder: (context) => PagingListener(
        controller: _pagingController,
        builder: (context, state, fetchNextPage) => PagedListView.separated(
          shrinkWrap: true,
          state: state,
          padding: globalMargin * 4,
          fetchNextPage: fetchNextPage,
          builderDelegate: PagedChildBuilderDelegate<Payment>(
            itemBuilder: (context, paymentItem, index) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (index == 0) const SizedBox(height: 16),
                  PaymentItem(payment: paymentItem),
                ],
              );
            },
            firstPageProgressIndicatorBuilder: (context) {
              return CustomListShimmer(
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
                svg:
                    Get.find<AssetsController>(
                      tag: AllControllersKey.assetsControllerKey,
                    ).getAsset(
                      Assets.of(
                        context,
                      ).images.svgs.wallet_transactions_no_item_svg,
                    ),
                text: 'no_payment_found'.tr,
              );
            },
            noMoreItemsIndicatorBuilder: (context) {
              return Text(
                'no_more_payment_found'.tr,
                textAlign: .center,
                style: theme.textTheme.bodyMedium,
              );
            },
          ),
          separatorBuilder: (context, index) {
            return const SizedBox(height: 12);
          },
        ),
      ),
    );
  }
}
