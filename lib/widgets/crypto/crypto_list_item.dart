// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../res/common/color_scheme_finder.dart';
import '../../res/key/all_controllers_key.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../controllers/stock_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/search_result.dart';
import '/../res/enum/crypto_list_type.dart';
import '/../widgets/common/custom_cached_network_image.dart';

class CryptoListItem extends StatefulWidget {
  final SearchResult crypto;
  final CryptoListType type;
  final VoidCallback onTap;

  const CryptoListItem({
    super.key,
    required this.crypto,
    required this.type,
    required this.onTap,
  });

  @override
  State<CryptoListItem> createState() => _CryptoListItemState();
}

class _CryptoListItemState extends State<CryptoListItem> {
  String stockLabelText = '';
  bool productHasStock = false;

  // BookmarkController bookmarkController = Get.find(
  //   tag: AllControllersKey.bookmarkControllerKey,
  // );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  // bool _isBookMarked = false;
  // bool isToggleLoading = false;

  @override
  void initState() {
    super.initState();

    //fill label text
    stockLabelText = makeStockLabelText();
    //fill product has stock
    productHasStock =
        widget.crypto.stockStatus != null &&
        widget.crypto.stockStatus != StockController.inStock;
  }

  // Future<void> toggleBookmark(SearchResult item) async {
  //   isToggleLoading = true;

  //   setState(() {
  //     _isBookMarked = !_isBookMarked;
  //   });
  //   await bookmarkController
  //       .toggleBookmarks(
  //     searchResult: item,
  //     isNeedUpdate: true,
  //   )
  //       .then((value) {
  //     if (!value) {
  //       showSnackBar(
  //         title: 'error'.tr,
  //         message: 'failed_operation'.tr,
  //         type: SnackBarType.fail,
  //       );
  //     }
  //   });

  //   setState(() {
  //     isToggleLoading = false;
  //   });
  // }

  // bool isBookMark() {
  //   _isBookMarked = bookmarkController.isBookmarked(
  //     moduleSlug: widget.crypto.moduleSlug,
  //     productSlug: widget.crypto.productSlug,
  //   );

  //   return _isBookMarked;
  // }

  Widget dailyPriceChangeSection() {
    if (widget.crypto.dailyPercentChange == null ||
        widget.crypto.dailyPercentChange == 0) {
      return const SizedBox.shrink();
    }

    var theme = Theme.of(context);
    Color textColor;
    String suffixText;

    //fix double value with two digit after decimal, remove possible + or -
    String dailyPercentChange = widget.crypto.dailyPercentChange!
        .toStringAsFixed(2)
        .replaceAll('-', '')
        .replaceAll('+', '');

    if (widget.crypto.dailyPercentChange! > 0) {
      textColor = ColorSchemeFinder().customColorsFinder().onGreenContainer!;
      suffixText = '+';
    } else {
      textColor = ColorSchemeFinder().customColorsFinder().redBorder!;
      suffixText = '-';
    }

    return Text(
      "$suffixText ${TextsController().convertDigitsByLocale(dailyPercentChange)}%",
      textDirection: TextsController().getReverseDirectionByLocale(),
      style: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w500,
        color: textColor,
      ),
    );
  }

  Widget cryptoDisplayedPriceSection() {
    var theme = Theme.of(context);

    num dollarPrice = widget.crypto.price;

    num? sellToCustomerCurrencyPrice =
        widget.crypto.sellToCustomerCurrencyPrice;

    num cryptoDisplayedPrice;

    if (widget.type == CryptoListType.swap) {
      return RichText(
        maxLines: 1,
        overflow: TextOverflow.fade,
        text: TextSpan(
          children: [
            TextSpan(
              text:
                  "${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(widget.crypto.price.toStringAsFixed(0))).seRagham()} ",
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            TextSpan(
              text: 'toman'.tr,
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      );
    }

    if (sellToCustomerCurrencyPrice != null) {
      cryptoDisplayedPrice = dollarPrice * sellToCustomerCurrencyPrice;
      return RichText(
        maxLines: 1,
        overflow: TextOverflow.fade,
        text: TextSpan(
          children: [
            TextSpan(
              text:
                  "${TextsController().convertDigitsByLocale(TextsController().removeTrailingZeros(cryptoDisplayedPrice.toToman())).seRagham()} ",
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            TextSpan(
              text: 'toman'.tr,
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      );
    } else {
      cryptoDisplayedPrice = dollarPrice;

      return RichText(
        maxLines: 1,
        overflow: TextOverflow.fade,
        textDirection: TextsController().getReverseDirectionByLocale(),
        text: TextSpan(
          children: [
            TextSpan(
              text: 'dollar'.tr,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            TextSpan(
              text: cryptoDisplayedPrice.toStringAsFixed(3),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }
  }

  //if stock label contain keyword just show keyword
  String makeStockLabelText() {
    Map<String, String> stockDetailText = {};
    String text = widget.crypto.stockLabel ?? "";

    //usage for extract keyword from stock label value
    stockDetailText = TextsController().splitStockLabelByKeyword(text);

    if (stockDetailText['keyword'] != '') {
      text = stockDetailText['keyword']!;
    } else {
      if (text.length > 14) {
        text = text.substring(0, 14);
      }
    }

    return text;
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return InkWell(
      onTap: widget.onTap,
      borderRadius: globalBorderRadius * 2,
      splashColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
      highlightColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
      child: Row(
        children: [
          const SizedBox(width: 8),
          // Use Obx for authController.isLoggedIn when logged status in changed
          Obx(() {
            return Column(
              children: [
                SizedBox(
                  width:
                      authController.isLoggedIn.value &&
                          widget.type != CryptoListType.modal
                      ? 8
                      : 16,
                ),
                // // Use GetBuilder for bookmarkController
                // if (authController.isAuth &&
                //     widget.type != CryptoListType.modal)
                //   GetBuilder<BookmarkController>(
                //     init: bookmarkController,
                //     builder: (controller) => IconButton(
                //       onPressed: () async {
                //         if (!isToggleLoading) {
                //           await toggleBookmark(widget.crypto);
                //         }
                //       },
                //       icon: (isToggleLoading ? _isBookMarked : isBookMark())
                //           ? Icon(
                //               Iconsax.star_1_bold,
                //               color: theme.colorScheme.primary,
                //               size: 20,
                //             )
                //           : Icon(
                //               Iconsax.star_linear,
                //               color: theme.colorScheme.onSurface,
                //               size: 20,
                //             ),
                //     ),
                //   ),
              ],
            );
          }),
          ClipRRect(
            borderRadius: globalBorderRadius * 2,
            child: SizedBox(
              height: 32,
              width: 32,
              child: CustomCachedNetworkImage(
                imageUrl: widget.crypto.imageUrl,
                needAuth: false,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.crypto.productNameFa ?? "",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${widget.crypto.productSymbol} / ${widget.crypto.productName}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (!productHasStock)
            Expanded(
              child: SizedBox(
                height: 70,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    cryptoDisplayedPriceSection(),
                    dailyPriceChangeSection(),
                  ],
                ),
              ),
            )
          else
            Container(
              height: 70,
              alignment: Alignment.center,
              child: Text(
                stockLabelText,
                style: widget.crypto.stockStatus == StockController.outOfStock
                    ? theme.textTheme.bodyMedium!.copyWith(
                        color: theme.colorScheme.outline,
                        fontWeight: FontWeight.w400,
                      )
                    : theme.textTheme.titleSmall!.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                maxLines: 1,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          const SizedBox(width: 16),
        ],
      ),
    );
  }
}
