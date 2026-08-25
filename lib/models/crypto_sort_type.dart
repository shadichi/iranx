// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../res/enum/crypto_sort_types.dart';

class CryptoSortType {
  final CryptoSortTypes sortType;
  final IconData icon;
  final Widget tabBarView;

  const CryptoSortType({
    required this.sortType,
    required this.icon,
    required this.tabBarView,
  });
}
