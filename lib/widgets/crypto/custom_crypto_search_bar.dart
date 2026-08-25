// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/crypto/crypto_search_controller.dart';
import '../../controllers/utils/text_controller.dart';
import '../../res/iconsax.dart';
import '../../res/key/all_controllers_key.dart';
import '../common/spin_kit_three_bounce.dart';
import '../textfield/custom_text_field.dart';
import '/../global_configs.dart';

class CustomCryptoSearchBar extends StatefulWidget {
  const CustomCryptoSearchBar({
    super.key,
    required this.hintText,
    this.neededBorder,
    this.initialValue,
  });

  final BoxBorder? neededBorder;
  final String hintText;
  final String? initialValue;

  @override
  State<CustomCryptoSearchBar> createState() => CustomCryptoSearchBarState();
}

class CustomCryptoSearchBarState extends State<CustomCryptoSearchBar> {
  bool isClearShow = false;
  TextEditingController controller = TextEditingController();
  FocusNode focusNode = FocusNode();

  CryptoSearchController cryptoSearchController = Get.find(
    tag: AllControllersKey.cryptoControllerKey,
  );

  @override
  void initState() {
    super.initState();
    controller.text = widget.initialValue ?? '';
  }

  void resetSearchKeyword() {
    //clear text editing controller
    controller.clear();
    // reset corresponding keyword from controller
    if (cryptoSearchController.isFromChangeCryptoModal) {
      cryptoSearchController.modalSelectedKeyword = '';
    } else {
      cryptoSearchController.selectedKeyword = '';
    }
    //reset sort type
    cryptoSearchController.resetSearchRelatedData();
  }

  /// Handles changes in the keyword input field.
  ///
  /// If the input `value` is non-empty and has 3 or more characters, it
  /// corrects the text using `TextsController.textCorrector`. The corrected
  /// keyword is then set in the `cryptoSearchController` as either the
  /// `modalSelectedKeyword` or the `selectedKeyword`, depending on whether
  /// the search is from a change crypto modal.
  /// Otherwise not change keyword at all
  void onKeywordValueChange(String value) {
    if (!(value.isNotEmpty && value.length < 2)) {
      String keyWord = TextsController().textCorrector(value);
      if (cryptoSearchController.isFromChangeCryptoModal) {
        cryptoSearchController.modalSelectedKeyword = keyWord;
      } else {
        cryptoSearchController.selectedKeyword = keyWord;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: globalBorderRadius * 2,
        border: widget.neededBorder,
      ),
      child: CustomTextField(
        parentContext: context,
        controller: controller,
        focusNode: focusNode,
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: EdgeInsets.zero,
          prefixIcon: Obx(
            () => cryptoSearchController.isSearchLoading.value
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: SpinKitThreeBounce(
                      color: theme.colorScheme.primary,
                      size: 10,
                    ),
                  )
                : Icon(
                    Iconsax.search_normal_1_linear,
                    color: theme.colorScheme.outline,
                  ),
          ),
          prefixIconColor: theme.colorScheme.onSurfaceVariant,
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  onPressed: resetSearchKeyword,
                  icon: const Icon(Icons.close_rounded),
                )
              : null,
          hintText: widget.hintText,
          hintStyle: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.outline.withValues(alpha: 0.8),
          ),
          floatingLabelBehavior: FloatingLabelBehavior.never,
        ),
        onChanged: onKeywordValueChange,
      ),
    );
  }
}
