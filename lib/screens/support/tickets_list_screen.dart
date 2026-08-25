// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:easy_debounce/easy_debounce.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../res/enum/status_types.dart';
import '../../res/iconsax.dart';
import '../../widgets/common/mini_custom_error_widget.dart';
import '/../controllers/profile/support_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../models/support/ticket.dart';
import '/../res/assets.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_back_button.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_no_item_section.dart';
import '/../widgets/common/custom_refresh_indicator.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';
import '/../widgets/shimmer/base/custom_list_shimmer.dart';
import '/../widgets/shimmer/ticket_item_shimmer.dart';
import '/../widgets/support/ticket_item.dart';

class TicketsListScreen extends StatefulWidget {
  final String? source;

  const TicketsListScreen({super.key, this.source});

  @override
  State<TicketsListScreen> createState() => _TicketsListScreenState();
}

class _TicketsListScreenState extends State<TicketsListScreen> {
  SupportController supportController = Get.find(
    tag: AllControllersKey.supportControllerKey,
  );

  bool _isScrolling = false;

  StreamSubscription? _subscription;

  PagingController<int, Ticket> get pagingController =>
      supportController.ticketsPagingController;

  void _onUpdateScroll(ScrollMetrics metrics) {
    if (metrics.axisDirection == AxisDirection.down) {
      EasyDebounce.debounce('FAB', const Duration(milliseconds: 10), () {
        setState(() {
          _isScrolling = true;
        });
      });
    }
  }

  void _onEndScroll(ScrollMetrics metrics) {
    if (metrics.axisDirection == AxisDirection.down) {
      EasyDebounce.debounce('FAB', const Duration(milliseconds: 500), () {
        setState(() {
          _isScrolling = false;
        });
      });
    }
  }

  @override
  void initState() {
    super.initState();
    supportController.setRefreshTicketStream();
    _subscription = supportController.refreshTicketList?.stream.listen((value) {
      if (value) pagingController.refresh();
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    supportController.refreshTicketList?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'message_to_support'.tr,
          style: theme.textTheme.titleMedium,
        ),
        centerTitle: false,
        backgroundColor: theme.colorScheme.surface,
        automaticallyImplyLeading: false,
        leading: CustomBackButton(
          onTap: () => AppNavigator.go(
            route: widget.source ?? "/${RoutesName.homeScreen}",
          ),
        ),
      ),
      isSafeAreaBottom: false,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          AppNavigator.goNamed(
            routeName: RoutesName.newTicketScreen,
            extra: {'source': widget.source},
          );
        },
        backgroundColor: theme.colorScheme.primaryContainer,
        label: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (Widget child, Animation<double> animation) =>
              FadeTransition(
                opacity: animation,
                child: SizeTransition(
                  sizeFactor: animation,
                  axis: Axis.horizontal,
                  child: child,
                ),
              ),
          child: _isScrolling
              ? Icon(
                  Iconsax.add_linear,
                  color: theme.colorScheme.onPrimaryContainer,
                )
              : Row(
                  children: [
                    Icon(
                      Iconsax.add_linear,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'new_ticket'.tr,
                      style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
        ),
      ),
      bodyBuilder: (BuildContext context) =>
          NotificationListener<ScrollNotification>(
            onNotification: (scrollNotification) {
              if (scrollNotification is ScrollUpdateNotification) {
                _onUpdateScroll(scrollNotification.metrics);
              } else if (scrollNotification is ScrollEndNotification) {
                _onEndScroll(scrollNotification.metrics);
              }
              return true;
            },
            //this screen need `RefreshIndicator` here because of `NotificationListener`
            child: CustomRefreshIndicator(
              onRefresh: () async => pagingController.refresh(),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Expanded(
                    child: PagingListener(
                      controller: pagingController,
                      builder: (context, state, fetchNextPage) =>
                          PagedListView.separated(
                            separatorBuilder: (context, index) {
                              return Padding(
                                padding: globalMargin * 4,
                                child: Divider(
                                  height: 0,
                                  color: theme.colorScheme.outlineVariant,
                                ),
                              );
                            },
                            shrinkWrap: true,
                            state: state,
                            fetchNextPage: fetchNextPage,
                            builderDelegate: PagedChildBuilderDelegate<Ticket>(
                              itemBuilder: (context, ticket, index) => InkWell(
                                onTap: () {
                                  AppNavigator.goNamed(
                                    routeName: RoutesName.ticketDetailsScreen,
                                    pathParameters: {'ticketId': ticket.id},
                                    extra: {'source': widget.source},
                                  );

                                  if (ticket.status.status ==
                                      StatusFlags.not_seen) {
                                    pagingController.refresh();
                                  }
                                },
                                child: TicketItemWidget(ticket: ticket),
                              ),
                              firstPageProgressIndicatorBuilder: (context) {
                                return CustomListShimmer(
                                  listItem: const TicketItemShimmer(),
                                  separator: Padding(
                                    padding: globalMargin * 4,
                                    child: Divider(
                                      color: theme.colorScheme.outlineVariant,
                                      height: 0,
                                    ),
                                  ),
                                );
                              },
                              newPageProgressIndicatorBuilder: (context) {
                                return const CustomItemShimmer(
                                  item: TicketItemShimmer(),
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
                                return CustomNoItemSection(
                                  svg:
                                      Get.find<AssetsController>(
                                        tag: AllControllersKey
                                            .assetsControllerKey,
                                      ).getAsset(
                                        Assets.of(
                                          context,
                                        ).images.svgs.emptytickets_svg,
                                      ),
                                  text: 'no_ticket_found'.tr,
                                );
                              },
                              noMoreItemsIndicatorBuilder: (context) {
                                return Column(
                                  children: [
                                    const SizedBox(height: 16),
                                    Text(
                                      'no_more_ticket_found'.tr,
                                      textAlign: .center,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}
