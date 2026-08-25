// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/profile/received_factor/received_factors_controller.dart';
import '../../res/key/all_controllers_key.dart';
import '../../widgets/common/mini_custom_error_widget.dart';
import '/../global_configs.dart';
import '/../models/received_factor.dart';
import '/../res/assets.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_modal_bottom_sheet.dart';
import '/../widgets/common/custom_no_item_section.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/profile/received_factor/received_factor_item.dart';
import '/../widgets/profile/received_factor/received_factor_modal.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';
import '/../widgets/shimmer/base/custom_list_shimmer.dart';
import '/../widgets/shimmer/order_factor_card_item_shimmer.dart';

class ReceivedFactorsScreen extends StatefulWidget {
  const ReceivedFactorsScreen({super.key});

  @override
  State<ReceivedFactorsScreen> createState() => _ReceivedFactorsScreenState();
}

class _ReceivedFactorsScreenState extends State<ReceivedFactorsScreen> {
  final ReceivedFactorsController receivedFactorsController =
      ReceivedFactorsController();

  PagingController<int, ReceivedFactor> get _pagingController =>
      receivedFactorsController.pagingController;

  @override
  void dispose() {
    _pagingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBarText: 'received_factors'.tr,
      appBarBottomDivider: true,
      appBarCenterTitle: false,
      backgroundColor: Color.alphaBlend(
        theme.colorScheme.primary.withValues(alpha: 0.05),
        theme.colorScheme.surface,
      ),
      onRefresh: () => _pagingController.refresh(),
      isSafeAreaBottom: false,
      bodyBuilder: (context) {
        return PagingListener(
          controller: _pagingController,
          builder: (context, state, fetchNextPage) => PagedListView.separated(
            padding: globalMargin * 4,
            state: state,
            fetchNextPage: fetchNextPage,
            shrinkWrap: true,
            builderDelegate: PagedChildBuilderDelegate<ReceivedFactor>(
              itemBuilder: (context, factor, index) {
                return ReceivedFactorItem(
                  receivedFactor: factor,
                  onTap: () {
                    CustomModalBottomSheet(
                      bottomSheetModal: ReceivedFactorModal(
                        receivedFactor: factor,
                      ),
                    ).openBottomSheet(context: context);
                  },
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
                  text: 'no_received_factor_found'.tr,
                );
              },
              noMoreItemsIndicatorBuilder: (context) {
                return Text(
                  'no_more_received_factor'.tr,
                  textAlign: .center,
                  style: theme.textTheme.bodyMedium,
                );
              },
            ),
            separatorBuilder: (context, index) {
              return const SizedBox(height: 8);
            },
          ),
        );
      },
    );
  }
}
