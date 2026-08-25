// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:easy_debounce/easy_debounce.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../res/iconsax.dart';
import '../common/custom_error_widget.dart';
import '../common/mini_custom_error_widget.dart';
import '../common/no_result_found_section.dart';
import '../shimmer/base/custom_item_shimmer.dart';
import '../shimmer/crypto_search_result_item_shimmer.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../controllers/crypto/crypto_search_controller.dart';
import '/../controllers/crypto/trade_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../models/search_result.dart';
import '/../res/enum/crypto_list_type.dart';
import '/../res/enum/crypto_sort_types.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_refresh_indicator.dart';
import '/../widgets/crypto/crypto_list_item.dart';
import '/../widgets/shimmer/base/custom_list_shimmer.dart';

class CryptoListSection extends StatefulWidget {
  final CryptoSortTypes sortType;
  final Function(String)? onTap;
  final int? dynamicPageSize;
  final double cryptoListSizeItem;
  final bool needRefresh;
  final CryptoListType listType;

  const CryptoListSection({
    super.key,
    required this.sortType,
    this.onTap,
    this.dynamicPageSize,
    this.cryptoListSizeItem = 72,
    this.needRefresh = true,
    required this.listType,
  });

  @override
  State<CryptoListSection> createState() => _CryptoListSectionState();
}

class _CryptoListSectionState extends State<CryptoListSection>
    with AutomaticKeepAliveClientMixin {
  bool isFailed = false;

  PagingController<int, SearchResult>? pagingController;

  CryptoSearchController cryptoSearchController = Get.find(
    tag: AllControllersKey.cryptoControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  TradeController tradeController = Get.find(
    tag: AllControllersKey.tradeControllerKey,
  );

  // BookmarkController bookmarkController = Get.find(
  //   tag: AllControllersKey.bookmarkControllerKey,
  // );

  @override
  void initState() {
    super.initState();

    if (widget.dynamicPageSize == null) initWorkers();

    pagingController = cryptoSearchController
        .createSearchResultsPagingController(
          sortType: widget.sortType,
          dynamicPageSize: widget.dynamicPageSize,
        );
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) super.setState(fn);
  }

  @override
  void dispose() {
    pagingController?.dispose();
    super.dispose();
  }

  void initWorkers() {
    (cryptoSearchController.isFromChangeCryptoModal
            ? cryptoSearchController.getModalSelectedKeyword
            : cryptoSearchController.getSelectedKeyword)
        .listen((value) {
          if (!(value.isNotEmpty && value.length < 2)) {
            EasyDebounce.debounce(
              '${widget.listType.name}_${widget.sortType.name}',
              const Duration(milliseconds: 500),
              () => pagingController?.refresh(),
            );
          }
        });
  }

  // Future<bool> getBookmarks() async {
  //   if (widget.listType != CryptoListType.modal) {
  //     if (authController.isAuth) {
  //       return await bookmarkController.getBookmarks();
  //     } else {
  //       return true;
  //     }
  //   }
  //   return true;
  // }

  void cryptoListItemClick(SearchResult searchResultItem) {
    var symbol =
        searchResultItem.productSymbol ?? tradeController.defaultCrypto;
    //apply on tap if provided
    if (widget.onTap != null) {
      widget.onTap!(symbol);
    } else {
      //navigate to trade screen
      AppNavigator.go(
        route: "/${RoutesName.tradeScreen}/$symbol",
        extra: {
          'source': AppNavigator.getCurrentUrl(),
          'isComeFromOtherMainPages': 'true',
        },
      );
    }
  }

  Widget _firstPageLoadingIndicator() {
    var theme = Theme.of(context);

    bool isCurrentlySearching = cryptoSearchController.isFromChangeCryptoModal
        ? cryptoSearchController.getModalSelectedKeyword.isNotEmpty
        : cryptoSearchController.getSelectedKeyword.isNotEmpty;

    List<SearchResult> cachedCryptoList = cryptoSearchController.getTargetList(
      type: widget.sortType,
    );

    Widget listShimmer = CustomListShimmer(
      listItem: const CryptoSearchResultItemShimmer(),
      itemCount: widget.dynamicPageSize ?? 4,
      scrollPhysics: widget.dynamicPageSize != null
          ? const NeverScrollableScrollPhysics()
          : const AlwaysScrollableScrollPhysics(),
      separator: Divider(
        height: 0,
        thickness: 1,
        color: theme.colorScheme.surfaceContainerHighest,
      ),
    );

    Widget cachedListSection = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemBuilder: (context, index) {
            return CryptoListItem(
              crypto: cachedCryptoList[index],
              type: widget.listType,
              onTap: () => cryptoListItemClick(cachedCryptoList[index]),
            );
          },
          separatorBuilder: (context, index) {
            return Padding(
              padding: globalMargin * 4,
              child: Row(
                children: [
                  const SizedBox(width: 48),
                  Expanded(
                    child: Divider(
                      height: 0,
                      thickness: 1,
                      color: theme.colorScheme.secondaryContainer.withValues(
                        alpha: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          itemCount: widget.dynamicPageSize ?? cachedCryptoList.length,
        ),
        Padding(
          padding: globalMargin * 4,
          child: Row(
            children: [
              const SizedBox(width: 48),
              Expanded(
                child: Divider(
                  height: 0,
                  thickness: 1,
                  color: theme.colorScheme.secondaryContainer.withValues(
                    alpha: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.dynamicPageSize != null) ...[
          SizedBox(
            height: 36,
            child: Center(
              child: TextButton(
                onPressed: () {
                  AppNavigator.goNamed(
                    routeName: RoutesName.marketScreen,
                    queryParameters: {'sortType': widget.sortType.name},
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'more'.tr,
                      style: theme.textTheme.bodySmall!.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Iconsax.arrow_down_1_linear,
                      color: theme.colorScheme.outline,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ] else ...[
          Container(
            height: 50,
            margin: globalMargin * 4,
            child: Center(
              child: Text(
                'no_more_item_found'.tr,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ),
          ),
        ],
      ],
    );

    //if currently search for crypto or cached is empty-> show Shimmer
    if (isCurrentlySearching || cachedCryptoList.isEmpty) {
      return listShimmer;
    } else {
      return cachedListSection;
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required when using AutomaticKeepAliveClientMixin

    var theme = Theme.of(context);

    double minHeight = widget.dynamicPageSize != null
        ? ((widget.cryptoListSizeItem * widget.dynamicPageSize!) +
              (widget.cryptoListSizeItem / 2))
        : 0;

    // show nothing if paging controller is not initialized
    if (pagingController == null) return const SizedBox.shrink();

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: CustomRefreshIndicator(
        onRefresh: () async {
          cryptoSearchController.resetSearchRelatedData();
          pagingController?.refresh();
        },
        notificationPredicate: (notification) => widget.needRefresh,
        child: PagingListener(
          controller: pagingController!,
          builder: (context, state, fetchNextPage) => PagedListView.separated(
            shrinkWrap: true,
            physics: widget.dynamicPageSize != null
                ? const NeverScrollableScrollPhysics()
                : const AlwaysScrollableScrollPhysics(),
            state: state,
            fetchNextPage: fetchNextPage,
            builderDelegate: PagedChildBuilderDelegate<SearchResult>(
              itemBuilder: (context, searchResultItem, index) {
                return InkWell(
                  child: CryptoListItem(
                    crypto: searchResultItem,
                    type: widget.listType,
                    onTap: () => cryptoListItemClick(searchResultItem),
                  ),
                );
              },
              firstPageProgressIndicatorBuilder: (context) {
                return ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight),
                  child: _firstPageLoadingIndicator(),
                );
              },
              newPageProgressIndicatorBuilder: (context) {
                return const CustomItemShimmer(
                  item: CryptoSearchResultItemShimmer(),
                );
              },
              newPageErrorIndicatorBuilder: (context) {
                return MiniCustomErrorWidget(
                  onRetry: pagingController?.fetchNextPage ?? () {},
                );
              },
              firstPageErrorIndicatorBuilder: (context) {
                return ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight),
                  child: Center(
                    child: CustomErrorWidget(
                      ignoreHeightParameter: false,
                      height: 362,
                      onRetry: () async {
                        pagingController?.refresh();
                      },
                    ),
                  ),
                );
              },
              noItemsFoundIndicatorBuilder: (context) {
                return ConstrainedBox(
                  constraints: BoxConstraints(minHeight: minHeight),
                  child: NoResultFoundSection(
                    onResearchTap: () async => pagingController?.refresh(),
                  ),
                );
              },
              noMoreItemsIndicatorBuilder: (context) {
                if (widget.dynamicPageSize != null) {
                  return SizedBox(
                    height: 36,
                    child: Center(
                      child: TextButton(
                        onPressed: () {
                          AppNavigator.goNamed(
                            routeName: RoutesName.marketScreen,
                            queryParameters: {'sortType': widget.sortType.name},
                          );
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'more'.tr,
                              style: theme.textTheme.bodySmall!.copyWith(
                                color: theme.colorScheme.outline,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Iconsax.arrow_down_1_linear,
                              color: theme.colorScheme.outline,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                } else {
                  return Container(
                    height: 50,
                    margin: globalMargin * 4,
                    child: Center(
                      child: Text(
                        'no_more_item_found'.tr,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ),
                  );
                }
              },
            ),
            separatorBuilder: (context, index) {
              return Padding(
                padding: globalMargin * 4,
                child: Row(
                  children: [
                    const SizedBox(width: 48),
                    Expanded(
                      child: Divider(
                        height: 0,
                        thickness: 1,
                        color: theme.colorScheme.secondaryContainer.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
