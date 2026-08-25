// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '/../res/iconsax.dart';
// import '/../res/key/all_controllers_key.dart';
// import '/../controllers/profile/bookmark_controller.dart';
// import '/../global_configs.dart';
// import '/../models/search_result.dart';
// import '/../widgets/common/custom_cached_network_image.dart';

// class BookmarkListItem extends StatefulWidget {
//   final SearchResult searchResult;
//   final Future<void> Function() toggleClickOnTap;
//   final bool isBookMark;

//   const BookmarkListItem({
//     super.key,
//     required this.toggleClickOnTap,
//     required this.searchResult,
//     required this.isBookMark,
//   });

//   @override
//   State<BookmarkListItem> createState() => _BookmarkListItemState();
// }

// class _BookmarkListItemState extends State<BookmarkListItem> {
//   bool isBookmarkToggleLoading = false;

//   BookmarkController bookmarkController = Get.find(
//     tag: AllControllersKey.bookmarkControllerKey,
//   );

//   bool _isBookmark = false;

//   @override
//   void initState() {
//     super.initState();
//     _isBookmark = widget.isBookMark;
//   }

//   Future<void> toggleBookmark() async {
//     isBookmarkToggleLoading = true;

//     setState(() {
//       _isBookmark = !_isBookmark;
//     });

//     await widget.toggleClickOnTap();

//     isBookmarkToggleLoading = false;
//   }

//   @override
//   Widget build(BuildContext context) {
//     var theme = Theme.of(context);

//     return Container(
//       padding: globalMargin * 4,
//       child: Row(
//         children: [
//           ClipRRect(
//             borderRadius: globalBorderRadius * 2,
//             child: SizedBox(
//               height: 32,
//               width: 32,
//               child: CustomCachedNetworkImage(
//                 imageUrl: widget.searchResult.imageUrl,
//                 needAuth: false,
//               ),
//             ),
//           ),
//           const SizedBox(width: 15),
//           Expanded(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 RichText(
//                   text: TextSpan(
//                     children: [
//                       if (widget.searchResult.productSymbol != null)
//                         TextSpan(
//                           text: '${widget.searchResult.productSymbol} / ',
//                           style: theme.textTheme.labelLarge?.copyWith(
//                             color: theme.colorScheme.outline,
//                           ),
//                         ),
//                       TextSpan(
//                         text: widget.searchResult.productName,
//                         style: theme.textTheme.titleSmall,
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 Text(
//                   widget.searchResult.productNameFa ??
//                       widget.searchResult.moduleName,
//                   style: theme.textTheme.bodySmall?.copyWith(
//                     color: theme.colorScheme.outline,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(width: 16),
//           SizedBox(
//             height: 70,
//             child: Center(
//               child: IconButton(
//                 splashColor: Colors.transparent,
//                 highlightColor: Colors.transparent,
//                 onPressed: () async {
//                   if (!isBookmarkToggleLoading) {
//                     await toggleBookmark();
//                   }
//                 },
//                 icon:
//                     (isBookmarkToggleLoading ? _isBookmark : widget.isBookMark)
//                         ? Icon(
//                             Iconsax.star_1_bold,
//                             color: theme.colorScheme.primary,
//                             size: 20,
//                           )
//                         : Icon(
//                             Iconsax.star_linear,
//                             color: theme.colorScheme.onSurface,
//                             size: 20,
//                           ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
