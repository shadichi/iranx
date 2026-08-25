// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../models/crypto_sort_type.dart';

// TabBar getCryptoTabBar({
//   required ThemeData theme,
//   required TabController tabController,
//   required List<CryptoSortType> cryptoList,
// }) {
//   return TabBar(
//     labelPadding: globalMargin * 3,
//     dividerHeight: 1,
//     isScrollable: true,
//     tabAlignment: TabAlignment.start,
//     dividerColor: theme.colorScheme.primaryContainer,
//     indicatorColor: theme.colorScheme.primary,
//     indicatorSize: TabBarIndicatorSize.label,
//     labelColor: theme.colorScheme.primary,
//     indicatorWeight: 1,
//     controller: tabController,
//     unselectedLabelStyle: theme.textTheme.labelMedium?.copyWith(
//       color: theme.colorScheme.onSurfaceVariant,
//     ),
//     labelStyle: theme.textTheme.labelMedium?.copyWith(
//       color: theme.colorScheme.primary,
//     ),
//     overlayColor: WidgetStateProperty.all(
//       Colors.transparent,
//     ),
//     tabs: List.generate(
//       cryptoList.length,
//       (index) => Tab(
//         child: Row(
//           children: [
//             Icon(
//               cryptoList[index].icon,
//               size: 16,
//             ),
//             const SizedBox(width: 4),
//             Text(
//               cryptoList[index].sortType.name.tr,
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }

TabBarView getCryptoTabBarView({
  required TabController tabController,
  required List<CryptoSortType> cryptoList,
}) {
  return TabBarView(
    controller: tabController,
    children: List.generate(
      cryptoList.length,
      (index) => cryptoList[index].tabBarView,
    ),
  );
}
