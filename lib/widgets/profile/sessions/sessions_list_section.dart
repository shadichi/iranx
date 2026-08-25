// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../../controllers/assets_controller.dart';
import '../../../controllers/utils/size_controller.dart';
import '../../../res/common/color_scheme_finder.dart';
import '../../../res/key/all_controllers_key.dart';
import '../../common/custom_error_widget.dart';
import '../../common/custom_no_item_section.dart';
import '../../common/custom_refresh_indicator.dart';
import '../../common/mini_custom_error_widget.dart';
import '../../shimmer/base/custom_item_shimmer.dart';
import '../../shimmer/base/custom_list_shimmer.dart';
import '../../shimmer/session_item_shimmer.dart';
import '/../controllers/profile/session_controller.dart';
import '/../global_configs.dart';
import '/../models/session.dart';
import '/../res/assets.dart';
import 'session_item.dart';

class SessionsListSection extends StatefulWidget {
  final bool isActiveSession;

  const SessionsListSection({super.key, required this.isActiveSession});

  @override
  State<SessionsListSection> createState() => _SessionsListSectionState();
}

class _SessionsListSectionState extends State<SessionsListSection>
    with AutomaticKeepAliveClientMixin {
  SessionController sessionController = Get.find(
    tag: AllControllersKey.sessionControllerKey,
  );

  PagingController<int, Session> get pagingController => widget.isActiveSession
      ? sessionController.activeSessionsPagingController
      : sessionController.loginHistoryPagingController;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    ThemeData theme = Theme.of(context);
    double height = SizeController().getHeightOfScreen(context);

    return CustomRefreshIndicator(
      onRefresh: () => Future.sync(() => pagingController.refresh()),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Expanded(
            child: PagingListener(
              controller: pagingController,
              builder: (context, state, fetchNextPage) =>
                  PagedListView.separated(
                    shrinkWrap: true,
                    physics: defaultScrollPhysics,
                    state: state,
                    fetchNextPage: fetchNextPage,
                    builderDelegate: PagedChildBuilderDelegate<Session>(
                      itemBuilder: (context, session, index) {
                        return SessionItem(
                          session: session,
                          isActiveSession: widget.isActiveSession,
                          afterTerminateSession: () async {
                            pagingController.refresh();
                          },
                        );
                      },
                      firstPageProgressIndicatorBuilder: (context) {
                        return CustomListShimmer(
                          listItem: const SessionItemShimmer(),
                        );
                      },
                      newPageProgressIndicatorBuilder: (context) {
                        return const CustomItemShimmer(
                          item: SessionItemShimmer(),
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
                          onRetry: () => pagingController.refresh(),
                        );
                      },
                      noItemsFoundIndicatorBuilder: (context) {
                        return SizedBox(
                          height: height,
                          child: Column(
                            mainAxisAlignment: .start,
                            children: [
                              const SizedBox(height: 50),
                              CustomNoItemSection(
                                text: 'no_session_found'.tr,
                                svg:
                                    Get.find<AssetsController>(
                                      tag:
                                          AllControllersKey.assetsControllerKey,
                                    ).getAsset(
                                      Assets.of(
                                        context,
                                      ).images.svgs.emptyorders_svg,
                                    ),
                              ),
                            ],
                          ),
                        );
                      },
                      noMoreItemsIndicatorBuilder: (context) {
                        return Column(
                          children: [
                            Text(
                              'no_more_session_found'.tr,
                              textAlign: .center,
                              style: theme.textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 100),
                          ],
                        );
                      },
                    ),
                    separatorBuilder: (BuildContext context, int index) {
                      return Padding(
                        padding: globalMargin * 4,
                        child: Divider(
                          thickness: 1,
                          color: ColorSchemeFinder()
                              .customColorsFinder()
                              .secondaryContainerVariant,
                        ),
                      );
                    },
                  ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
