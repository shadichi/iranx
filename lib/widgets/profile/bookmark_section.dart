// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//

// import '../../controllers/assets_controller.dart';
// import '/../res/enum/custom_snackbar_position.dart';
// import '/../widgets/common/snack_bars.dart';
// import '/../widgets/common/custom_login_section.dart';
// import '/../controllers/authentication/auth_controller.dart';
// import '/../res/enum/crypto_list_type.dart';
// import '/../widgets/common/custom_refresh_indicator.dart';
// import '/../res/assets.dart';
// import '/../widgets/common/custom_no_item_section.dart';
// import '/../res/key/all_controllers_key.dart';
// import '/../controllers/profile/bookmark_controller.dart';
// import '/../controllers/routes/route_helper.dart';
// import '/../models/route/routes_name.dart';
// import '/../widgets/common/custom_error_widget.dart';
// import '/../widgets/profile/bookmark_list_item.dart';
// import '/../widgets/shimmer/base/custom_list_shimmer.dart';
// import '/../widgets/shimmer/bookmark_list_item_shimmer.dart';
// import '/../models/search_result.dart';

// class BookmarkSection extends StatefulWidget {
//   final Function(String)? onTap;
//   final CryptoListType listType;
//   const BookmarkSection({
//     super.key,
//     this.onTap,
//     required this.listType,
//   });

//   @override
//   State<BookmarkSection> createState() => _BookmarkSectionState();
// }

// class _BookmarkSectionState extends State<BookmarkSection>
//     with AutomaticKeepAliveClientMixin {
//   bool isLoading = true;
//   bool showError = false;
//   BookmarkController bookmarkController = Get.find(
//     tag: AllControllersKey.bookmarkControllerKey,
//   );

//   AuthController authController = Get.find(
//     tag: AllControllersKey.authControllerKey,
//   );

//   List<SearchResult> bookmarks = [];
//   List<bool> isBookmark = [];

//   bool isToggleClick = false;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback(
//       (_) async => await fetchBookmarks(),
//     );
//   }

//   Future<void> fetchBookmarks() async {
//     setState(() {
//       isLoading = true;
//       showError = false;
//     });
//     await bookmarkController.getBookmarks().then((bookmarkListsResult) {
//       if (bookmarkListsResult) {
//         initBookmarkList();
//       } else {
//         if (bookmarkController.haveToInitBookmark == null) {
//           showError = true;
//         }
//       }
//     });

//     setState(() {
//       isLoading = false;
//     });
//   }

//   void initBookmarkList() {
//     bookmarks = List.from(bookmarkController.searchResults);

//     isBookmark = List.generate(
//       bookmarks.length,
//       (index) => true,
//     );

//     isToggleClick = false;
//   }

//   Future<void> toggleBookmark(int index) async {
//     if (isBookmark[index]) isToggleClick = true;

//     bookmarkController.sectionType = widget.listType;

//     await bookmarkController
//         .toggleBookmarks(
//       searchResult: bookmarks[index],
//       isNeedUpdate: false,
//     )
//         .then((isSuccess) {
//       if (isSuccess) {
//         setState(() {
//           isBookmark[index] = !isBookmark[index];
//         });
//       } else {
//         showSnackBar(
//           title: 'error'.tr,
//           message: 'toggle_unSuccess'.tr,
//           type: SnackBarType.fail,
//         );
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     super.build(context);
//     var theme = Theme.of(context);

//     return !authController.isAuth
//         ? CustomLoginSection(
//             text: 'please_login_to_view_bookmarks'.tr,
//             actionOnCloseAuth: () async {
//               await fetchBookmarks();
//             },
//           )
//         : GetBuilder(
//             init: bookmarkController,
//             builder: (controllerContext) {
//               if (!isToggleClick ||
//                   bookmarkController.isToggleFromTrade ||
//                   bookmarkController.sectionType != widget.listType) {
//                 // three conditions is for :
//                 // isToggleClick : is for when user toggle bookmark in current screen and must show previous bookmark list and not rebuild it
//                 // bookmarkController.isToggleFromTrade : is for when user toggle bookmark from trade and need to rebuild this list for all sections
//                 // bookmarkController.sectionType != widget.listType : is for when user toggle from other section and must rebuild this section
//                 initBookmarkList();
//               }
//               return CustomRefreshIndicator(
//                 child: isLoading
//                     ? Column(
//                         children: [
//                           Expanded(
//                             child: CustomListShimmer(
//                               listItem: const BookmarkListItemShimmer(),
//                               itemCount: 6,
//                               separator: Divider(
//                                 color:
//                                     theme.colorScheme.surfaceContainerHighest,
//                                 height: 1,
//                               ),
//                             ),
//                           )
//                         ],
//                       )
//                     : showError
//                         ? CustomErrorWidget(
//                             onRetry: () async => await fetchBookmarks(),
//                           )
//                         : bookmarks.isEmpty
//                             ? CustomRefreshIndicator(
//                                 onRefresh: () async => await fetchBookmarks(),
//                                 child: ListView(
//                                   shrinkWrap: true,
//                                   children: [
//                                     CustomNoItemSection(
//                                       svg: Get.find<AssetsController>(
//                                         tag: AllControllersKey
//                                             .assetsControllerKey,
//                                       ).getAsset(
//                                         Assets.of(context)
//                                             .images
//                                             .svgs
//                                             .not_found_svg,
//                                       ),
//                                       text: "no_bookmarks_found".tr,
//                                     ),
//                                   ],
//                                 ),
//                               )
//                             : ListView.separated(
//                                 itemCount: bookmarks.length,
//                                 separatorBuilder:
//                                     (BuildContext context, int index) {
//                                   return Divider(
//                                     height: 2,
//                                     thickness: 2,
//                                     color: theme.colorScheme.primary.withValues(
//                                       alpha: 0.05,
//                                     ),
//                                   );
//                                 },
//                                 itemBuilder: (BuildContext context, int index) {
//                                   SearchResult bookmarkedResult =
//                                       bookmarks[index];
//                                   return InkWell(
//                                     onTap: () {
//                                       if (widget.onTap != null) {
//                                         widget.onTap!(
//                                             bookmarkedResult.productSymbol ??
//                                                 '');
//                                       } else {
//                                        AppNavigator.go( route:
//                                           "/${RoutesName.tradeScreen}/${bookmarkedResult.productSymbol}",
//                                           extra: {
//                                             'source':
//                                                 RouteHelper.getCurrentUrl()
//                                                     .toString(),
//                                             'isComeFromCalculator': 'true',
//                                           },
//                                         );
//                                       }
//                                     },
//                                     splashColor: theme
//                                         .colorScheme.primaryContainer
//                                         .withValues(
//                                       alpha: 0.5,
//                                     ),
//                                     highlightColor: theme
//                                         .colorScheme.primaryContainer
//                                         .withValues(
//                                       alpha: 0.5,
//                                     ),
//                                     child: BookmarkListItem(
//                                       searchResult: bookmarkedResult,
//                                       toggleClickOnTap: () =>
//                                           toggleBookmark(index),
//                                       isBookMark: isBookmark[index],
//                                     ),
//                                   );
//                                 },
//                               ),
//                 onRefresh: () async => await fetchBookmarks(),
//               );
//             },
//           );
//   }

//   @override
//   bool get wantKeepAlive => true;
// }
