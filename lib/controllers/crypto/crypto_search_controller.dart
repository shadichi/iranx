// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../res/enum/crypto_sort_types.dart';
import '../authentication/auth_controller.dart';
import '../http/http_controller.dart';
import '/../controllers/server_controller.dart';
import '/../global_configs.dart';
import '/../models/search_result.dart';
import '/../res/common/pagination_helpers.dart';
import '/../res/key/all_controllers_key.dart';

class CryptoSearchController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  String _apiMessage = nullString;

  PagingController<int, SearchResult> createSearchResultsPagingController({
    required CryptoSortTypes sortType,
    int? dynamicPageSize,
  }) {
    return createIntPagingController(
      pageSize: dynamicPageSize ?? defaultPaginationPageSize,
      isSinglePage: dynamicPageSize != null,
      fetchPage: (pageKey, controller) => _getSearchResults(
        pageKey: pageKey,
        sortType: sortType,
        dynamicPageSize: dynamicPageSize,
      ),
    );
  }

  final List<SearchResult> _bestCryptoSearchResults = [];
  final List<SearchResult> _newestCryptoSearchResults = [];
  final List<SearchResult> _bestSellerCryptoSearchResults = [];

  // final Rxn<SortType> _selectedSortType = Rxn<SortType>(SortType.defaultSort);

  //selected keyword for market body search
  final RxString _selectedKeyword = ''.obs;

  //selected keyword for modal search section
  final RxString _modalSelectedKeyword = ''.obs;

  bool isFromChangeCryptoModal = false;

  final RxBool _isSearchLoading = false.obs;

  //all getter
  String get apiMessage => _apiMessage;

  List<SearchResult> get bestCryptoSearchResults => _bestCryptoSearchResults;

  List<SearchResult> get newestCryptoSearchResults =>
      _newestCryptoSearchResults;

  List<SearchResult> get bestSellerCryptoSearchResults =>
      _bestSellerCryptoSearchResults;

  // Rxn<SortType> get getSelectedSortType => _selectedSortType;

  RxString get getSelectedKeyword => _selectedKeyword;

  RxString get getModalSelectedKeyword => _modalSelectedKeyword;

  RxBool get isSearchLoading => _isSearchLoading;

  //all setters
  // set selectedSortType(SortType value) => _selectedSortType.value = value;

  set selectedKeyword(String value) => _selectedKeyword.value = value;

  set modalSelectedKeyword(String value) => _modalSelectedKeyword.value = value;

  void resetSearchRelatedData() {
    // _selectedSortType.value = SortType.defaultSort;
    //Fixme: if sort work in back end FIX this :D

    // update();
  }

  void resetSearchControllerVariables({
    required bool isFromChangeCryptoModal,
    bool needResetSearchRelatedData = true,
  }) {
    //set isFromChangeCryptoModal to true/false
    isFromChangeCryptoModal = isFromChangeCryptoModal;
    //reset modal selected keyword
    //_modalSelectedKeyword.value = '';
    //reset search related data - e.g. sort type to default
    if (needResetSearchRelatedData) {
      resetSearchRelatedData();
    }
  }

  List<SearchResult> getTargetList({required CryptoSortTypes type}) {
    switch (type) {
      case CryptoSortTypes.best_crypto:
        return _bestCryptoSearchResults;

      case CryptoSortTypes.newest:
        return _newestCryptoSearchResults;

      case CryptoSortTypes.best_seller:
        return _bestSellerCryptoSearchResults;

      case CryptoSortTypes.favorites:
        return [];
    }
  }

  void _setCacheList({
    required List<SearchResult> targetCryptoList,
    required List data,
  }) {
    targetCryptoList.clear();
    for (var result in data) {
      targetCryptoList.add(SearchResult.fromJson(result));
    }
  }

  Future<List<SearchResult>> _getSearchResults({
    required int pageKey,
    required CryptoSortTypes sortType,
    int? dynamicPageSize,
  }) async {
    final completer = Completer<List<SearchResult>>();
    List<SearchResult> targetCryptoList = getTargetList(type: sortType);

    if (targetCryptoList.isNotEmpty) _isSearchLoading.value = true;

    Map<String, dynamic> params = {
      'paginate': true,
      'page': pageKey,
      'sort_key': cryptoSortTypesToString(cryptoSortTypes: sortType),
      'sort_type': 'desc',
      'query': dynamicPageSize == null
          ? isFromChangeCryptoModal
                ? _modalSelectedKeyword.value
                : _selectedKeyword.value
          : '',
    };

    await ApiService.instance.request(
      method: HttpMethod.get,
      url:
          '${serverController.server.serverAddressWithoutV}public/modules/crypto/v1/client/listProduct',

      headers: HttpController().getHeader(
        needAuth: authController.isAuth,
        // needSecretsInfo: !authController.isAuth,
      ),
      queryParameters: params,
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        _isSearchLoading.value = false;
        completer.completeError(error);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        _isSearchLoading.value = false;
        completer.completeError(error);
      },
      onSuccess: (response) {
        final data = response.data['data'];

        List<SearchResult> newItems = [];

        bool isCurrentlySearching = isFromChangeCryptoModal
            ? _modalSelectedKeyword.isNotEmpty
            : _selectedKeyword.isNotEmpty;

        //caching logic for page one only
        // - if is in quick access, always fill cache -> dynamicPageSize != null
        //only fill cache when not searching the items
        if (data is List &&
            data.isNotEmpty &&
            pageKey == 1 &&
            (dynamicPageSize != null || !isCurrentlySearching)) {
          _setCacheList(targetCryptoList: targetCryptoList, data: data);
        }

        for (var result in data) {
          newItems.add(SearchResult.fromJson(result));
        }

        //take out dynamicPageSize items from the new upcoming cryptos from API
        if (dynamicPageSize != null) {
          newItems = newItems.take(dynamicPageSize).toList();
        }

        _isSearchLoading.value = false;

        //making loading false for success is handle in screen after fully client-side pagination
        completer.complete(newItems);
      },
    );

    return completer.future;
  }
}
