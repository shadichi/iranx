// import 'dart:async';

// import 'package:get/get.dart';

// import '/../res/enum/crypto_list_type.dart';
// import '/../res/crypto_module.dart';
// import '../web_service/api_service.dart';
// import '/../models/bookmark.dart';
// import '/../models/search_result.dart';
// import '/../res/key/all_controllers_key.dart';
// import '/../res/key/all_shared_storage_key.dart';
// import '../server_controller.dart';

// class BookmarkController extends GetxController {
//   ServerController serverController = Get.find(
//     tag: AllControllersKey.serverControllerKey,
//   );

//   List<Bookmark>? _bookmarks;

//   List<SearchResult> _searchResults = [];

//   CryptoListType _sectionType = CryptoListType.quickAccess;

//   bool? _haveToInitBookmark;

//   bool _isToggleFromTrade = false;

//   List<Bookmark>? get bookmarks => _bookmarks;

//   List<SearchResult> get searchResults => _searchResults;

//   bool? get haveToInitBookmark => _haveToInitBookmark;

//   int _userBookmarkSharedStorageId = -1;

//   int get userBookmarkSharedStorageId => _userBookmarkSharedStorageId;

//   bool get isToggleFromTrade => _isToggleFromTrade;

//   CryptoListType get sectionType => _sectionType;

//   set sectionType(CryptoListType type) => _sectionType = type;

//   set isToggleFromTrade(bool value) => _isToggleFromTrade = value;

//   resetBookmarkVariables() {
//     _bookmarks = null;
//     _haveToInitBookmark = null;
//     _userBookmarkSharedStorageId = -1;
//   }

//   /* * get bookmarks
//   * 404 -> not yet marked anything as bookmarked
//   * 200 -> return a list of bookmarked items
//   * other errors -> not got set to true
//   * */
//   Future<bool> getBookmarks() async {
//     resetBookmarkVariables();

//     Completer<bool> result = Completer();
//     _searchResults.clear();

//     final url =
//         "${serverController.server.sharedStorageServerAddress}getKey?key=${AllSharedStorageKeys.bookMarkSharedStorageKey}";

//     await ApiService.instance.request(
//       method: HttpMethod.get,
//       url: url,
//       onSuccess: (response) {
//         _haveToInitBookmark = false;

//         _userBookmarkSharedStorageId = response.data['data']['id'];

//         _bookmarks = [];

//         for (var item in response.data['data']['value']) {
//           if (item['moduleSlug'] == CryptoModule.crypto.slug) {
//             Bookmark bookmark = Bookmark.fromJson(item);
//             _bookmarks?.add(bookmark);
//             _searchResults.add(
//               SearchResult(
//                 productName: bookmark.productName,
//                 productSlug: bookmark.productSlug,
//                 moduleName: bookmark.moduleName,
//                 productSymbol:
//                     Uri.parse(bookmark.route).queryParameters['symbol'],
//                 moduleSlug: bookmark.moduleSlug,
//                 imageUrl: bookmark.productImageUrl,
//                 imageUrl16X9:
//                     bookmark.productImageUrl16X9 ?? bookmark.productImageUrl,
//                 productId: "",
//                 productNameFa: null,
//                 moduleId: "",
//               ),
//             );
//           }
//         }

//         update();
//         result.complete(true);
//       },
//       onCatchDioException: (e) {
//         if (e.response?.statusCode == 404) {
//           //not found means user has not mark anything as bookmarked yet in the server
//           _haveToInitBookmark = true;
//           _bookmarks = [];
//           result.complete(true);
//         } else {
//           result.complete(false);
//         }
//       },
//       onCatchException: (e) {
//         resetBookmarkVariables();
//         result.complete(false);
//       },
//     );

//     return result.future;
//   }

//   Future<bool> toggleBookmarks({
//     required SearchResult searchResult,
//     bool isNeedUpdate = true,
//   }) async {
//     _isToggleFromTrade = isNeedUpdate;

//     await getBookmarks();

//     final Completer<bool> result = Completer();

//     if (_haveToInitBookmark == null) return false;
//     //convert search selected result to bookmark model

//     final baseUrl = !_haveToInitBookmark!
//         ? "${serverController.server.sharedStorageServerAddress}$_userBookmarkSharedStorageId"
//         : serverController.server.sharedStorageServerAddress;

//     List<Bookmark> tempBookmarks =
//         _bookmarks == null ? [] : List.from(_bookmarks!);

//     Bookmark item = _convertToBookmark(searchResult);

//     var bookmarkedItem = tempBookmarks.firstWhereOrNull(
//       (value) =>
//           value.moduleSlug == item.moduleSlug &&
//           value.productSlug == item.productSlug,
//     );

//     if (bookmarkedItem == null) {
//       //item was not already bookmarked
//       //add them to bookmarks
//       tempBookmarks.add(item);
//     } else {
//       //item was bookmarked
//       tempBookmarks.removeWhere(
//         (value) =>
//             value.productSlug == bookmarkedItem.productSlug &&
//             value.moduleSlug == bookmarkedItem.moduleSlug,
//       );
//     }

//     Map<String, dynamic> payload = {
//       'key': AllSharedStorageKeys.bookMarkSharedStorageKey,
//       'value': tempBookmarks.map((item) => item.toJson()).toList()
//     };

//     await ApiService.instance.request(
//       method: _haveToInitBookmark! ? HttpMethod.post : HttpMethod.put,
//       data: payload,
//       url: baseUrl,
//       onSuccess: (response) async {
//         await getBookmarks();
//         result.complete(true);
//       },
//       onCatchDioException: (e) {
//         //nothing needed to do here
//       },
//       onCatchException: (e) {
//         //nothing needed to do here
//       },
//     );
//     return result.future;
//   }

//   bool isBookmarked({required String moduleSlug, required String productSlug}) {
//     return _bookmarks?.any((bookmark) =>
//             bookmark.moduleSlug == moduleSlug &&
//             bookmark.productSlug == productSlug) ??
//         false;
//   }

//   Bookmark _convertToBookmark(SearchResult searchResult) {
//     final productRoute =
//         '/view/${CryptoModule.crypto.slug}/coin?symbol=${searchResult.productSymbol}&type=Buy';

//     return Bookmark(
//       productSlug: searchResult.productSlug,
//       productName: searchResult.productName,
//       productImageUrl: searchResult.imageUrl,
//       productImageUrl16X9: searchResult.imageUrl16X9,
//       moduleSlug: searchResult.moduleSlug,
//       moduleName: searchResult.moduleName,
//       route: productRoute,
//     );
//   }
// }
