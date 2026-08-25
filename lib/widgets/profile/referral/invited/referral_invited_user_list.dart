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
import '../../../shimmer/referral_sub_user_item_shimmer.dart';
import '/../controllers/profile/referrals_controller.dart';
import '/../global_configs.dart';
import '/../models/profile/referrals/referral_invited_user.dart';
import '/../res/assets.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_no_item_section.dart';
import 'referral_invited_user_item.dart';

class ReferralInvitedUserList extends StatefulWidget {
  const ReferralInvitedUserList({super.key});

  @override
  State<ReferralInvitedUserList> createState() =>
      _ReferralInvitedUserListState();
}

class _ReferralInvitedUserListState extends State<ReferralInvitedUserList>
    with AutomaticKeepAliveClientMixin {
  ReferralController referralController = Get.find(
    tag: AllControllersKey.referralControllerKey,
  );

  PagingController<int, ReferralInvitedUser> get pagingController =>
      referralController.referralInvitedUsersPagingController;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    var theme = Theme.of(context);

    return Padding(
      padding: globalMargin * 4,
      child: Column(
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
                      fetchNextPage: fetchNextPage,
                      physics: const AlwaysScrollableScrollPhysics(),
                      builderDelegate:
                          PagedChildBuilderDelegate<ReferralInvitedUser>(
                            itemBuilder:
                                (context, referralSubUserItem, index) =>
                                    ReferralInvitedUserItem(
                                      referralSubUser: referralSubUserItem,
                                    ),
                            firstPageProgressIndicatorBuilder: (context) {
                              return CustomListShimmer(
                                listItem: const ReferralSubUserItemShimmer(),
                              );
                            },
                            newPageProgressIndicatorBuilder: (context) {
                              return const CustomItemShimmer(
                                item: ReferralSubUserItemShimmer(),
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
                                text: 'no_referral_user_found'.tr,
                                svg:
                                    Get.find<AssetsController>(
                                      tag:
                                          AllControllersKey.assetsControllerKey,
                                    ).getAsset(
                                      Assets.of(
                                        context,
                                      ).images.svgs.not_found_svg,
                                    ),
                              );
                            },
                            noMoreItemsIndicatorBuilder: (context) {
                              return Center(
                                child: Text(
                                  'no_more_referral_user_found'.tr,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              );
                            },
                          ),
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
