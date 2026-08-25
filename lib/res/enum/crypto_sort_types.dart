// ignore_for_file: constant_identifier_names

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../widgets/crypto/crypto_list_section.dart';
import '../iconsax.dart';
import '/../models/crypto_sort_type.dart';
import 'crypto_list_type.dart';

enum CryptoSortTypes { best_crypto, best_seller, newest, favorites }

//this function is used to send type to API for fetching crypto list with target sort key
String cryptoSortTypesToString({CryptoSortTypes? cryptoSortTypes}) {
  switch (cryptoSortTypes) {
    case CryptoSortTypes.best_crypto:
      return "";
    case CryptoSortTypes.best_seller:
      return "dailyChangePercent";
    case CryptoSortTypes.newest:
      return "created_at";
    case CryptoSortTypes.favorites:
      return "favorites";
    default:
      return "";
  }
}

CryptoSortTypes stringToCryptoSortTypes(String? cryptoSortTypes) {
  switch (cryptoSortTypes) {
    case "bestCrypto":
      return CryptoSortTypes.best_crypto;
    case "bestSeller":
      return CryptoSortTypes.best_seller;
    case 'favorites':
      return CryptoSortTypes.favorites;
    case 'newest':
      return CryptoSortTypes.newest;
    default:
      return CryptoSortTypes.best_crypto;
  }
}

class CryptoSortTypeListParams {
  final int? length;
  // handle on tab when clicked in modal
  final Function(String)? cryptoItemsOnTap;
  final CryptoListType type;
  final bool needRefresh;

  CryptoSortTypeListParams({
    this.length,
    this.cryptoItemsOnTap,
    required this.type,
    this.needRefresh = true,
  });
}

List<CryptoSortType> cryptoSortTypeList({
  required CryptoSortTypeListParams params,
}) {
  double cryptoListSizeItem = 72;

  return [
    CryptoSortType(
      sortType: CryptoSortTypes.best_crypto,
      icon: Iconsax.category_linear,
      tabBarView: CryptoListSection(
        key: GlobalKey(),
        onTap: params.cryptoItemsOnTap,
        needRefresh: params.length == null && params.needRefresh,
        sortType: CryptoSortTypes.best_crypto,
        dynamicPageSize: params.length,
        cryptoListSizeItem: cryptoListSizeItem,
        listType: params.type,
      ),
    ),
    // CryptoSortType(
    //   sortType: CryptoSortTypes.best_seller,
    //   icon: Iconsax.trend_up_linear,
    //   tabBarView: CryptoListSection(
    //     key: GlobalKey(),
    //     pagingController: PagingController(firstPageKey: 1),
    //     onTap: cryptoItemsOnTap,
    //     needRefresh: length == null && needRefresh,
    //     sortType: CryptoSortTypes.best_seller,
    //     dynamicPageSize: length,
    //     cryptoListSizeItem: cryptoListSizeItem,
    //     listType: type,
    //   ),
    // ),
    // CryptoSortType(
    //   sortType: CryptoSortTypes.newest,
    //   icon: Iconsax.verify_linear,
    //   tabBarView: CryptoListSection(
    //     key: GlobalKey(),
    //     pagingController: PagingController(firstPageKey: 1),
    //     onTap: cryptoItemsOnTap,
    //     needRefresh: length == null && needRefresh,
    //     sortType: CryptoSortTypes.newest,
    //     dynamicPageSize: length,
    //     cryptoListSizeItem: cryptoListSizeItem,
    //     listType: type,
    //   ),
    // ),
    // CryptoSortType(
    //   sortType: CryptoSortTypes.favorites,
    //   icon: Iconsax.star_linear,
    //   tabBarView: BookmarkSection(
    //     listType: type,
    //     onTap: cryptoItemsOnTap,
    //   ),
    // ),
  ];
}
