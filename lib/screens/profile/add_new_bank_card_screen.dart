// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:authorization_kyc/authorization_kyc.dart' as kyc;
import 'package:get/get.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../models/authorization/autho_doc.dart';
import '../../models/update_bank_card_params.dart';
import '../../res/enum/status_types.dart';
import '/../controllers/authorization/autho_controller.dart';
import '/../controllers/bank_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../models/alert/alert_type.dart';
import '/../models/bank/bank.dart';
import '/../res/common/button_style.dart';
import '/../res/enum/alert_types.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/alert/custom_alert.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/common/snack_bars.dart';
import '/../widgets/shimmer/add_bank_card_screen_shimmer.dart';
import '/../widgets/shimmer/base/custom_item_shimmer.dart';
import '/../widgets/textfield/custom_text_field.dart';

class AddNewBankCardScreen extends StatefulWidget {
  final bool isEdit;
  final String cardNumber;
  final String cardId;
  final String bankName;
  final String shebaNumber;

  const AddNewBankCardScreen({
    super.key,
    this.isEdit = false,
    this.cardId = '',
    this.bankName = '',
    this.cardNumber = '',
    this.shebaNumber = '',
  });

  @override
  State<AddNewBankCardScreen> createState() => _AddNewBankCardScreenState();
}

class _AddNewBankCardScreenState extends State<AddNewBankCardScreen> {
  AuthOController authOController = Get.find(
    tag: AllControllersKey.authOControllerKey,
  );

  BankController bankController = BankController();
  bool isLoading = false;
  bool isShebaLoading = false;
  Bank bank = defaultBank;

  String? shebaErrorText;

  //new authorization process related vars
  /*
  * if user does not have above level one AuthO
  * navigate to the select autho screen
  * otherwise it can add new bank card to its account
  * */
  bool isAuthOStatusLoading = false;
  bool isNeedToAuth = false;

  TextEditingController shebaNumberController = TextEditingController();

  //4 box of card number related vars
  String cardNumberText = "";
  final List<TextEditingController> cardNumberControllers = List.generate(
    4,
    (index) => TextEditingController(),
  );
  final List<FocusNode> cardNumberFocusNodes = List.generate(
    4,
    (index) => FocusNode(),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      handleCardNumberAndSheba();
      getAuthoStatus();
    });
  }

  @override
  void dispose() {
    for (FocusNode focusNode in cardNumberFocusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  void onCardTextChanged(String value, int index) async {
    //if user entered 4 number -> move to next box
    if (value.length == 4) {
      //if it is not the last box, focus to next box
      if (index < 3) {
        FocusScope.of(context).requestFocus(cardNumberFocusNodes[index + 1]);
      } else {
        //otherwise, lose add focus
        FocusScope.of(context).requestFocus(FocusNode());
      }
      //if user deleted the last number -> move to previous box
    } else if (value.isEmpty) {
      if (index > 0) {
        FocusScope.of(context).requestFocus(cardNumberFocusNodes[index - 1]);
      } else {
        //if no number in the first box, lose focus
        FocusScope.of(context).requestFocus(FocusNode());
      }
    }

    setCardNumberValue();
  }

  void setShebaNumber(String shebaNumber) {
    // Define the regex to match a valid sheba number format:
    // - Starts with 'IR' (optional)
    // - Followed by digits, allowing spaces or dashes in between
    RegExp regExp = RegExp(r'(?:IR)?[\s-]*(\d[\s-]*)+');

    // Match the input against the regex
    final Match? match = regExp.firstMatch(shebaNumber);

    if (match != null) {
      // Extract the matched part and remove all non-numeric characters
      String cleanedShebaNumber = match
          .group(0)!
          .replaceAll(RegExp(r'[^\d]'), ''); // Remove everything except digits

      // If the cleaned number starts with 'IR', remove the first two characters
      if (cleanedShebaNumber.startsWith('IR')) {
        cleanedShebaNumber = cleanedShebaNumber.substring(2);
      }

      // Update the controller with the cleaned number
      shebaNumberController.text = cleanedShebaNumber;

      // Trigger the change callback
      onShebaNumberChange(shebaNumberController.text);
    } else {
      // Handle invalid input (optional)
      debugPrint("Invalid SHEBA number format.");
    }
  }

  void setCardNumberValue({bool getSheba = true}) async {
    cardNumberText = '';
    for (TextEditingController cardNumberPart in cardNumberControllers) {
      cardNumberText += cardNumberPart.text;
    }

    if (cardNumberText.length < 6) {
      //reset bank infos
      bank = defaultBank;
    }
    //get bank infos
    if (cardNumberText.length >= 6 && bank == defaultBank) {
      bank = bankController.getBankInfo(cardNumberText);
    }
    if (cardNumberText.length == 16 && getSheba) {
      await getShebaNUmber(cardNumberText);
    }
    //update bank card number
    setState(() {});
  }

  String handleCardNumberUsingRegex(String input) {
    // Define the regex to match a valid card number format
    RegExp regExp = RegExp(r'\b\d{4}[-\s]?\d{4}[-\s]?\d{4}[-\s]?\d{4}\b');

    // Find the first match in the input string
    final Match? match = regExp.firstMatch(input);
    // Extract the matched card number and remove any '-' or ' ' characters
    return match?.group(0)?.replaceAll(RegExp(r'[-\s]'), '') ?? '';
  }

  //for fill card number in edit mode
  void setCardNumber(String cardNumber, {bool getSheba = false}) {
    if (cardNumber.isNotEmpty) {
      //6219-8619-0896-7002
      //6219 8619 0896 7002
      //6219861908967002
      // any text where there is 16 digits in it ->e.g. remove 6219861908967002 something else in here
      cardNumber = handleCardNumberUsingRegex(cardNumber);

      //handle regex like
      List<String> cardNumberPartList = cardNumber
          .formatCardNumber(withSpace: false)
          .split('-');

      if (cardNumberPartList.length == cardNumberControllers.length) {
        for (int i = 0; i < cardNumberPartList.length; i++) {
          cardNumberControllers[i].text = cardNumberPartList[i];
        }
      }
    } else {
      for (int i = 0; i < cardNumberControllers.length; i++) {
        cardNumberControllers[i].text = '';
      }
    }
    setCardNumberValue(getSheba: getSheba);
  }

  void handleCardNumberAndSheba() {
    setState(() {
      setCardNumber(widget.isEdit ? widget.cardNumber : '');
      shebaNumberController.text = widget.isEdit ? widget.shebaNumber : '';
    });
  }

  void onShebaNumberChange(String? value) {
    String text = value?.replaceAll(RegExp(r'[IR-\s]*'), '') ?? '';
    setState(() {
      if (text.length > 24) {
        shebaErrorText = 'sheba_number_must_be_24'.tr;
      } else if (text.length == 24 || text.isEmpty) {
        shebaErrorText = null;
      } else {
        shebaErrorText = 'sheba_number_must_be_24'.tr;
      }
    });
  }

  Future<void> getAuthoStatus() async {
    if (!widget.isEdit) {
      setState(() {
        isAuthOStatusLoading = true;
      });
      bool result = await authOController.getAuthOStatusRelatedVars(
        needRefresh: true,
      );

      if (result) {
        if (authOController.authOStatus == null) return;

        // Find identity info doc
        AuthODoc? doc = authOController.authOStatus?.docs.firstWhereOrNull(
          (AuthODoc item) =>
              item.type == kyc.AuthorizationSteps.identityInformation,
        );

        // If doc not empty and identity info not verify
        // User should add identity info first and then add bank card
        isNeedToAuth = doc == null || doc.status.status != StatusFlags.verify;
      }

      setState(() {
        isAuthOStatusLoading = false;
      });
    }
  }

  Future<void> updateBankCard() async {
    setState(() {
      isLoading = true;
    });
    await bankController
        .updateBankCard(
          params: UpdateBankCardParams(
            cardId: widget.cardId,
            cardNumber: cardNumberText,
            shebaNumber: shebaNumberController.text,
            bankName: bank.nameFa,
          ),
        )
        .then((value) {
          if (value != null) {
            AppNavigator.pop(result: true);
            showSnackBar(
              title: 'success'.tr,
              message: value,
              type: SnackBarType.success,
            );
          } else {
            showSnackBar(
              title: 'error'.tr,
              message: bankController.apiMessage,
              type: SnackBarType.fail,
            );
          }
        });
    setState(() {
      isLoading = false;
    });
  }

  Future<void> saveBankCard() async {
    setState(() {
      isLoading = true;
    });
    await bankController
        .addBankCard(bank.nameFa, cardNumberText, shebaNumberController.text)
        .then((value) {
          if (value != null) {
            AppNavigator.pop(result: true);
            showSnackBar(
              title: 'success'.tr,
              message: value,
              type: SnackBarType.success,
            );
          } else {
            showSnackBar(
              title: 'error'.tr,
              message: bankController.apiMessage,
              type: SnackBarType.fail,
            );
          }
        });
    setState(() {
      isLoading = false;
    });
  }

  Future<void> handleButtonPressed() async {
    // Early return if loading or authentication is required
    if (isAuthOStatusLoading || isNeedToAuth) {
      return;
    }

    // Validate input fields
    final isInputValid =
        cardNumberText.length == 16 &&
        shebaNumberController.text.length == 24 &&
        !isLoading;

    // Perform action based on edit mode
    if (isInputValid) {
      widget.isEdit ? await updateBankCard() : await saveBankCard();
    }
  }

  Future<void> getShebaNUmber(String cardNumber) async {
    //get sheba
    setState(() {
      isShebaLoading = true;
    });

    final shebaNumber = await bankController.getShebaNumber(cardNumber);
    if (shebaNumber != null) {
      setState(() {
        shebaNumberController.text = shebaNumber;
      });
    }
    setState(() {
      isShebaLoading = false;
    });
  }

  void pasteShebaNumber() async {
    ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);

    if (data != null) {
      shebaNumberController.text = data.text ?? '';
      setShebaNumber(data.text!);
    }

    if (!mounted) return;
    FocusScope.of(context).requestFocus(FocusNode());
  }

  Future<void> pasteCardNumber(BuildContext context) async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data == null) return;

    setCardNumber(data.text ?? '', getSheba: (data.text ?? '').isNotEmpty);
    if (!context.mounted) return;
    FocusScope.of(context).requestFocus(FocusNode());
  }

  Widget _buildAuthAlert() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 14),
        CustomAlert(
          alertType: AlertType(
            type: AlertTypes.fail,
            alertTitle: 'authorization'.tr,
            alertDesc: 'add_bank_card_need_auth'.tr,
            button: 'go_to_auth'.tr,
          ),
          needIcon: false,
          needTitle: false,
          onTap: () {
            authOController.navigateToAuthorizationScreen(
              source: AppNavigator.getCurrentUrl(),
            );
          },
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  Widget _buildCardNumberField(BuildContext context, int index) {
    return Expanded(
      child: CustomTextField(
        parentContext: context,
        contextMenuBuilder: (menuContext, editableTextState) {
          return _buildCardNumberContextMenu(
            menuContext,
            editableTextState,
            index,
          );
        },
        controller: cardNumberControllers[index],
        focusNode: cardNumberFocusNodes[index],
        textDirection: TextDirection.ltr,
        keyboardType: TextInputType.number,
        maxLength: 4,
        enabled: !isNeedToAuth,
        textAlign: TextAlign.center,
        borderRadius: globalBorderRadius * 2,
        onChanged: (value) => onCardTextChanged(value, index),
      ),
    );
  }

  Widget _buildCardNumberContextMenu(
    BuildContext context,
    EditableTextState editableTextState,
    int index,
  ) {
    if (index > 0) {
      FocusScope.of(context).requestFocus(cardNumberFocusNodes[0]);
      return Container();
    }

    return AdaptiveTextSelectionToolbar(
      anchors: editableTextState.contextMenuAnchors,
      children: [
        TextSelectionToolbarTextButton(
          padding: globalMargin * 4,
          onPressed: () => pasteCardNumber(context),
          child: Text('paste'.tr),
        ),
      ],
    );
  }

  Widget _buildShebaField(BuildContext context, ThemeData theme) {
    return CustomTextField(
      controller: shebaNumberController,
      labelText: 'sheba_number'.tr,
      parentContext: context,
      textDirection: TextDirection.ltr,
      enabled: !isShebaLoading && !isNeedToAuth,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.done,
      suffixIcon: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(width: 10),
          Text('IR', style: theme.textTheme.labelLarge),
        ],
      ),
      needFormatTextFieldNumber: true,
      errorText: shebaErrorText,
      onChanged: onShebaNumberChange,
      suffixIconConstraints: const BoxConstraints(maxWidth: 50),
      contextMenuBuilder:
          (BuildContext context, EditableTextState editableTextState) {
            return AdaptiveTextSelectionToolbar(
              anchors: editableTextState.contextMenuAnchors,
              children: [
                TextSelectionToolbarTextButton(
                  padding: globalMargin * 4,
                  onPressed: pasteShebaNumber,
                  child: Text('paste'.tr),
                ),
              ],
            );
          },
    );
  }

  List<Widget> _buildFormChildren(BuildContext context, ThemeData theme) {
    return [
      if (isNeedToAuth) ...[
        _buildAuthAlert(),
      ] else ...[
        const SizedBox(height: 24),
      ],
      Row(
        children: [
          Expanded(
            child: Text(
              'enter_your_bank_card_number'.tr,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.start,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        spacing: 16,
        textDirection: TextDirection.ltr,
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          4,
          (index) => _buildCardNumberField(context, index),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'bank_card_account_holder'.tr,
        style: theme.textTheme.bodySmall!.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 32),
      _buildShebaField(context, theme),
      const SizedBox(height: 24),
    ];
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBarBottomLoading: isLoading || isShebaLoading,
      appBarText: widget.isEdit ? 'edit_card'.tr : 'add_new_card'.tr,
      appBarBottomDivider: true,
      isContentLoading: isAuthOStatusLoading,
      loadingBuilder: (context) => const AddBankCardScreenShimmer(),
      bottomSheetLoadingBuilder: (context) => CustomItemShimmer(
        item: Container(
          height: 48,
          decoration: BoxDecoration(
            borderRadius: globalBorderRadius * 1.5,
            color: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
      ),
      bottomSheet: FilledButton(
        style: buttonStyle,
        onPressed:
            cardNumberText.length == 16 && !isShebaLoading && !isNeedToAuth
            ? handleButtonPressed
            : null,
        child: Text(widget.isEdit ? 'edit_card'.tr : 'save_new_bank_card'.tr),
      ),
      bodyBuilder: (context) {
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: globalMargin * 4,
                children: _buildFormChildren(context, theme),
              ),
            ),
          ],
        );
      },
    );
  }
}
