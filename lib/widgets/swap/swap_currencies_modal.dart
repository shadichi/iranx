// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/swap/swap_controller.dart';
import '../../controllers/utils/size_controller.dart';
import '../../global_configs.dart';
import '../../models/search_result.dart';
import '../../models/swap/swap_currency.dart';
import '../../res/assets.dart';
import '../../res/enum/crypto_list_type.dart';
import '../../res/enum/swap_currency_type.dart';
import '../../res/iconsax.dart';
import '../../res/key/all_controllers_key.dart';
import '../common/custom_no_item_section.dart';
import '../crypto/crypto_list_item.dart';
import '../textfield/custom_text_field.dart';

class SwapCurrenciesModal extends StatefulWidget {
  final SwapCurrencyType type;

  const SwapCurrenciesModal({super.key, required this.type});

  @override
  State<SwapCurrenciesModal> createState() => _SwapCurrenciesModalState();
}

class _SwapCurrenciesModalState extends State<SwapCurrenciesModal> {
  List<SwapCurrency> filteredSourceList = [];
  List<SwapCurrency> filteredDestinationList = [];

  SwapController swapController = Get.find(
    tag: AllControllersKey.swapControllerKey,
  );

  TextEditingController searchTextEditingController = TextEditingController();

  // Filter source list base on farsi/english name and token(symbol)
  // This filter is internal and didn't use api
  void _filterSourceList(String searchText) {
    setState(() {
      filteredSourceList = swapController.sourceCurrencies.where((item) {
        bool nameEng = item.name.toLowerCase().contains(
          searchText.toLowerCase(),
        );
        bool faName = item.faName.toLowerCase().contains(
          searchText.toLowerCase(),
        );
        bool symbol = item.token.toLowerCase().contains(
          searchText.toLowerCase(),
        );
        faName = item.faName.toLowerCase().contains(searchText.toLowerCase());
        return nameEng || faName || symbol;
      }).toList();
    });
  }

  void _filterDestinationList(String searchText) {
    setState(() {
      filteredDestinationList = swapController.destinationCurrencies.where((
        item,
      ) {
        bool nameEng = item.name.toLowerCase().contains(
          searchText.toLowerCase(),
        );
        bool faName = item.faName.toLowerCase().contains(
          searchText.toLowerCase(),
        );
        bool symbol = item.token.toLowerCase().contains(
          searchText.toLowerCase(),
        );
        faName = item.faName.toLowerCase().contains(searchText.toLowerCase());
        return nameEng || faName || symbol;
      }).toList();
    });
  }

  @override
  initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        filteredSourceList = swapController.sourceCurrencies;
        filteredDestinationList = swapController.destinationCurrencies;
      });
    });
    super.initState();
  }

  // Handle list count base on filter list and type
  int get handleCount {
    int itemCount = 0;

    switch (widget.type) {
      case SwapCurrencyType.source:
        itemCount = filteredSourceList.length;
      case SwapCurrencyType.destination:
        itemCount = filteredDestinationList.length;
    }

    return itemCount;
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    double height = SizeController().getHeightOfScreen(context);

    return Container(
      constraints: BoxConstraints(
        maxHeight: height * 0.7,
        minHeight: height * 0.7,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: globalMargin * 4,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          CustomTextField(
            controller: searchTextEditingController,
            labelText: 'search_among_crypto'.tr,
            parentContext: context,
            floatingLabelBehavior: FloatingLabelBehavior.never,
            onChanged: (searchText) {
              // Handle search base on type
              switch (widget.type) {
                case SwapCurrencyType.source:
                  _filterSourceList(searchText);
                case SwapCurrencyType.destination:
                  _filterDestinationList(searchText);
              }
            },
            prefixIcon: Icon(
              size: 24,
              Iconsax.search_normal_linear,
              color: theme.colorScheme.outline,
            ),
            suffixIcon: IconButton(
              onPressed: () {
                // Remove focus
                FocusScope.of(context).unfocus();

                // Remove controller text
                searchTextEditingController.text = '';

                // Handle refresh list
                switch (widget.type) {
                  case SwapCurrencyType.source:
                    filteredSourceList = swapController.sourceCurrencies;
                  case SwapCurrencyType.destination:
                    filteredDestinationList =
                        swapController.destinationCurrencies;
                }

                // Update ui
                setState(() {});
              },
              icon: searchTextEditingController.text.trim().isNotEmpty
                  ? Icon(
                      size: 18,
                      Icons.close_rounded,
                      color: theme.colorScheme.outline,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: 8),

          if (handleCount == 0) ...[
            CustomNoItemSection(
              svg: Get.find<AssetsController>(
                tag: AllControllersKey.assetsControllerKey,
              ).getAsset(Assets.of(context).images.svgs.not_found_svg),
              text: 'no_result_found'.tr,
            ),
          ] else ...[
            ListView.separated(
              shrinkWrap: true,
              itemCount: handleCount,
              itemBuilder: (BuildContext context, int index) {
                bool isSource = widget.type == SwapCurrencyType.source;

                return CryptoListItem(
                  type: CryptoListType.swap,
                  // Close modal and then handle onTap in calculator section
                  onTap: () => AppNavigator.pop(
                    result: isSource
                        ? filteredSourceList[index].token
                        : filteredDestinationList[index].token,
                  ),
                  // Change swap to searchResult to prevent implement widget again
                  crypto: SearchResult(
                    moduleId: '',
                    moduleName: '',
                    moduleSlug: '',
                    productName: isSource
                        ? filteredSourceList[index].name
                        : filteredDestinationList[index].name,
                    productId: isSource
                        ? filteredSourceList[index].id
                        : filteredDestinationList[index].id,
                    productSlug: isSource
                        ? filteredSourceList[index].token
                        : filteredDestinationList[index].token,
                    productNameFa: isSource
                        ? filteredSourceList[index].faName
                        : filteredDestinationList[index].faName,
                    productSymbol: isSource
                        ? filteredSourceList[index].token
                        : filteredDestinationList[index].token,
                    imageUrl: isSource
                        ? filteredSourceList[index].logo
                        : filteredDestinationList[index].logo,
                    imageUrl16X9: isSource
                        ? filteredSourceList[index].logo
                        : filteredDestinationList[index].logo,
                    dailyPercentChange: isSource
                        ? filteredSourceList[index].dailyChangePercent
                        : filteredDestinationList[index].dailyChangePercent,
                    price: isSource
                        ? filteredSourceList[index].sellPrice
                        : filteredDestinationList[index].sellPrice,
                  ),
                );
              },
              separatorBuilder: (BuildContext context, int index) {
                return Divider(
                  height: 0,
                  color: theme.colorScheme.secondaryContainer,
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
