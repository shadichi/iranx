// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../../../controllers/assets_controller.dart';
import '../../../common/mini_custom_error_widget.dart';
import '../../../shimmer/base/custom_item_shimmer.dart';
import '../../../shimmer/base/custom_list_shimmer.dart';
import '../../../shimmer/referral_income_item_shimmer.dart';
import '/../controllers/profile/referrals_controller.dart';
import '/../global_configs.dart';
import '/../models/profile/referrals/referral_income.dart';
import '/../res/assets.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_no_item_section.dart';
import 'referral_income_item.dart';

class ReferralIncomeList extends StatefulWidget {
  const ReferralIncomeList({super.key});

  @override
  State<ReferralIncomeList> createState() => _ReferralIncomeListWidgetState();
}

class _ReferralIncomeListWidgetState extends State<ReferralIncomeList>
    with AutomaticKeepAliveClientMixin {
  ReferralController referralController = Get.find(
    tag: AllControllersKey.referralControllerKey,
  );

  PagingController<int, ReferralIncome> get pagingController =>
      referralController.referralIncomesPagingController;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    var theme = Theme.of(context);

    return Column(
      children: [
        const SizedBox(height: 20),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => pagingController.refresh(),
            child: PagingListener(
              controller: pagingController,
              builder: (context, state, fetchNextPage) =>
                  PagedListView.separated(
                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 10);
                    },
                    shrinkWrap: true,
                    state: state,
                    padding: globalMargin * 4,
                    fetchNextPage: fetchNextPage,
                    physics: const AlwaysScrollableScrollPhysics(),
                    builderDelegate: PagedChildBuilderDelegate<ReferralIncome>(
                      itemBuilder: (context, referralIncomeItem, index) {
                        return ReferralIncomeItem(
                          referralIncome: referralIncomeItem,
                        );
                      },
                      firstPageProgressIndicatorBuilder: (context) {
                        return CustomListShimmer(
                          listItem: const ReferralIncomeItemShimmer(),
                        );
                      },
                      newPageProgressIndicatorBuilder: (context) {
                        return const CustomItemShimmer(
                          item: ReferralIncomeItemShimmer(),
                        );
                      },
                      newPageErrorIndicatorBuilder: (context) {
                        return MiniCustomErrorWidget(
                          onRetry: pagingController.fetchNextPage,
                        );
                      },
                      firstPageErrorIndicatorBuilder: (context) {
                        return CustomErrorWidget(
                          onRetry: () => pagingController.refresh(),
                          ignoreHeightParameter: false,
                        );
                      },
                      noItemsFoundIndicatorBuilder: (context) {
                        return CustomNoItemSection(
                          text: 'no_referral_income_found'.tr,
                          svg:
                              Get.find<AssetsController>(
                                tag: AllControllersKey.assetsControllerKey,
                              ).getAsset(
                                Assets.of(context).images.svgs.not_found_svg,
                              ),
                        );
                      },
                      noMoreItemsIndicatorBuilder: (context) {
                        return Text(
                          'no_more_referral_income_found'.tr,
                          style: theme.textTheme.bodyMedium,
                          textAlign: .center,
                        );
                      },
                    ),
                  ),
            ),
          ),
        ),
      ],
    );
  }
}
