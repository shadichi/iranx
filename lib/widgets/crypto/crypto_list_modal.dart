// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/utils/size_controller.dart';
import '/../controllers/crypto/crypto_search_controller.dart';
import '/../global_configs.dart';
import '/../models/crypto_sort_type.dart';
import '/../res/enum/crypto_list_type.dart';
import '/../res/enum/crypto_sort_types.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/crypto/custom_crypto_search_bar.dart';
import 'crypto_tab_bar.dart';

class CryptoListModal extends StatefulWidget {
  const CryptoListModal({super.key});

  @override
  State<CryptoListModal> createState() => _CryptoListModalState();
}

class _CryptoListModalState extends State<CryptoListModal>
    with SingleTickerProviderStateMixin {
  TabController? tabController;

  CryptoSearchController searchController = Get.find(
    tag: AllControllersKey.cryptoControllerKey,
  );

  List<CryptoSortType> cryptoList = [];

  @override
  void initState() {
    super.initState();

    initCryptoList();

    tabController = TabController(length: cryptoList.length, vsync: this);
  }

  void initCryptoList() {
    //rest search controller variables with true isFromChangeCryptoModal
    searchController.resetSearchControllerVariables(
      isFromChangeCryptoModal: true,
    );

    cryptoList = cryptoSortTypeList(
      params: CryptoSortTypeListParams(
        type: CryptoListType.modal,
        cryptoItemsOnTap: (String symbol) {
          searchController.resetSearchControllerVariables(
            isFromChangeCryptoModal: false,
          );
          //close modal
          AppNavigator.pop(result: symbol);
        },
        needRefresh: false,
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();

    searchController.resetSearchControllerVariables(
      isFromChangeCryptoModal: false,
      needResetSearchRelatedData: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    double modalHeight = SizeController().getHeightOfScreen(context) * 0.7;

    return SizedBox(
      height: modalHeight,
      child: Column(
        children: [
          const SizedBox(height: 21),
          Padding(
            padding: globalMargin * 4,
            child: CustomCryptoSearchBar(
              neededBorder: Border.all(
                color: theme.colorScheme.secondaryContainer,
                width: 1,
              ),
              hintText: "search_among_crypto".tr,
              initialValue: searchController.getModalSelectedKeyword.value,
            ),
          ),
          const SizedBox(height: 16),
          // getCryptoTabBar(
          //   theme: theme,
          //   tabController: tabController!,
          //   cryptoList: cryptoList,
          // ),
          Expanded(
            child: getCryptoTabBarView(
              tabController: tabController!,
              cryptoList: cryptoList,
            ),
          ),
        ],
      ),
    );
  }
}
