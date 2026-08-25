// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../common/snack_bars.dart';
import '../../textfield/custom_text_field.dart';
import '/../controllers/authorization/autho_controller.dart';
import '/../controllers/profile/totp_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/common/button_style.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/key/all_controllers_key.dart';

class TotpDeactivateModal extends StatefulWidget {
  const TotpDeactivateModal({super.key});

  @override
  State<TotpDeactivateModal> createState() => _TotpDeactivateModalState();
}

class _TotpDeactivateModalState extends State<TotpDeactivateModal> {
  bool isLoading = false;
  bool showSendTotpCode = false;

  AuthOController authOController = Get.find(
    tag: AllControllersKey.authOControllerKey,
  );

  TotpController totpController = Get.find(
    tag: AllControllersKey.totpControllerKey,
  );

  TextEditingController codeController = TextEditingController();

  Future<void> _deactivateTotp() async {
    // Check code length first
    if (codeController.text.length < 6) {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: 'otp_code_should_contains_six_number'.tr,
      );
      return;
    }

    setState(() => isLoading = true);

    // Deactivation TOTP request
    bool result = await totpController.activateOrDeactivateTotp(
      activate: false,
      totp: codeController.text,
      phoneNumber: authOController.authOStatus?.mobile ?? "",
    );

    if (result) {
      showSnackBar(
        title: 'success'.tr,
        type: SnackBarType.success,
        message: totpController.apiMessage,
      );
      AppNavigator.pop();
    } else {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: totpController.apiMessage,
      );
    }

    setState(() => isLoading = false);
  }

  Widget _detailText(ThemeData theme) => !showSendTotpCode
      ? Text(
          'login_with_two_factor_authentication_activated'.tr,
          style: theme.textTheme.bodyMedium,
        )
      : RichText(
          text: TextSpan(
            text: 'by'.tr,
            style: theme.textTheme.bodyMedium,
            children: [
              TextSpan(
                text: 'inactive'.tr,
                style: theme.textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text: 'otp_description'.trParams({
                  'mobile': TextsController().convertDigitsByLocale(
                    authOController.authOStatus?.mobile ?? "",
                  ),
                }),
                style: theme.textTheme.bodyMedium,
              ),
              TextSpan(
                text: '\n${'for'.tr}',
                style: theme.textTheme.bodyMedium,
              ),
              TextSpan(
                text: 'deactivation'.tr,
                style: theme.textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text: 'totp_from_application'.tr,
                style: theme.textTheme.bodyMedium,
              ),
              TextSpan(
                text: 'authenticator'.tr,
                style: theme.textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text: 'enter_what_you_receive_in_this_field'.tr,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        );

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    double width = SizeController().getWidthOfScreen(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        isLoading ? const LinearProgressIndicator() : const SizedBox(height: 4),
        ListView(
          shrinkWrap: true,
          padding: globalMargin * 5,
          children: [
            const SizedBox(height: 24),
            _detailText(theme),
            if (showSendTotpCode) ...[
              const SizedBox(height: 16),
              CustomTextField(
                maxLength: 6,
                parentContext: context,
                enabled: !isLoading,
                controller: codeController,
                labelText: 'verification_code'.tr,
                keyboardType: TextInputType.number,
                onSubmitted: (value) => _deactivateTotp(),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: width,
              child: FilledButton(
                onPressed: isLoading
                    ? null
                    : () async {
                        if (!showSendTotpCode) {
                          setState(() => showSendTotpCode = true);
                        } else {
                          // Send totp code for deactivation
                          await _deactivateTotp();
                        }
                      },
                style: buttonStyle,
                child: Text(
                  !showSendTotpCode ? 'request_deactivation'.tr : 'send_otp'.tr,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ],
    );
  }
}
