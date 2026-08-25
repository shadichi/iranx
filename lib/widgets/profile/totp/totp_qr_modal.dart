// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';
import 'package:qr_flutter/qr_flutter.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../common/dotted_border.dart';
import '../../common/snack_bars.dart';
import '../../textfield/custom_text_field.dart';
import '/../controllers/authorization/autho_controller.dart';
import '/../controllers/profile/totp_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../controllers/utils/timer_controller.dart';
import '/../global_configs.dart';
import '/../res/common/button_style.dart';
import '/../res/enum/custom_snackbar_position.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';

class TotpQRModal extends StatefulWidget {
  const TotpQRModal({super.key});

  @override
  State<TotpQRModal> createState() => _TotpQRModalState();
}

class _TotpQRModalState extends State<TotpQRModal> {
  AuthOController authOController = Get.find(
    tag: AllControllersKey.authOControllerKey,
  );

  TotpController totpController = Get.find(
    tag: AllControllersKey.totpControllerKey,
  );

  TextEditingController codeController = TextEditingController();

  int countDown = 300;

  bool isLoading = false;

  void _startTimer() {
    const oneSec = Duration(seconds: 1);

    Timer.periodic(oneSec, (Timer timer) {
      setState(() {
        if (countDown <= 0) {
          AppNavigator.pop();
        } else {
          //update countDown in UI
          countDown--;
        }
      });
    });
  }

  // Extract the secret key from the secretAddress that server provides
  String? getTotpSecretKey() {
    if (totpController.secretAddress == null) return null;
    Uri uri = Uri.parse(totpController.secretAddress!);
    return uri.queryParameters['secret'];
  }

  Future<void> _sendOtp() async {
    // Check code length first
    if ((codeController.text.length) < 6) {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: 'otp_code_should_contains_six_number'.tr,
      );

      return;
    }

    await _activateTotp();
  }

  // Active TOTP
  Future<void> _activateTotp() async {
    // Check code length first done already in onPressed -> no need to do again here
    setState(() => isLoading = true);

    bool result = await totpController.activateOrDeactivateTotp(
      activate: true,
      totp: codeController.text.toEnglishDigit(),
      phoneNumber: authOController.authOStatus?.mobile ?? '',
    );

    if (!result) {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: totpController.apiMessage,
      );
    } else {
      AppNavigator.pop();
    }

    setState(() => isLoading = false);
  }

  void _copyAddressText() async {
    bool result = await TextsController().copyTextToClipboard(
      getTotpSecretKey() ?? '',
    );

    if (result) {
      showSnackBar(
        title: 'success'.tr,
        type: SnackBarType.success,
        message: 'content_copied'.tr,
      );
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startTimer();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    double width = SizeController().getWidthOfScreen(context);

    return ListView(
      shrinkWrap: true,
      children: [
        isLoading ? const LinearProgressIndicator() : const SizedBox(height: 4),
        Container(
          width: width,
          padding: globalMargin * 5,
          child: Column(
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'login_security_settings'.tr,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                      textAlign: TextAlign.start,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      TextsController().convertDigitsByLocale('1'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.surface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'two_factor_authentication_step_one'.tr,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      TextsController().convertDigitsByLocale('2'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.surface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'two_factor_authentication_step_two'.tr,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: globalBorderRadius * 2,
                child: QrImageView(
                  data: totpController.secretAddress ?? '',
                  version: QrVersions.auto,
                  size: 147,
                  gapless: false,
                  dataModuleStyle: QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: theme.colorScheme.onSurface,
                  ),
                  eyeStyle: QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'or'.tr,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _copyAddressText,
                child: DottedBorder(
                  borderRadius: globalBorderRadius,
                  color: theme.colorScheme.outlineVariant,
                  child: Padding(
                    padding: globalMargin * 4,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            getTotpSecretKey() ?? '',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 26),
                        IconButton(
                          onPressed: _copyAddressText,
                          icon: Icon(
                            Iconsax.copy_linear,
                            color: theme.colorScheme.primary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      TextsController().convertDigitsByLocale('3'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.surface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'two_factor_authentication_step_three'.tr,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              CustomTextField(
                labelText: 'verification_code'.tr,
                parentContext: context,
                keyboardType: TextInputType.number,
                controller: codeController,
                maxLength: 6,
                enabled: !isLoading,
                onSubmitted: (value) => isLoading ? null : _sendOtp(),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    textDirection: TextDirection.ltr,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 25,
                        height: 25,
                        alignment: Alignment.centerRight,
                        child: Text(
                          TextsController().convertDigitsByLocale(
                            TimerController().minutesDisplayString(countDown),
                          ),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      const Text(':'),
                      Container(
                        width: 30,
                        height: 25,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          TextsController().convertDigitsByLocale(
                            TimerController().secondsDisplayString(countDown),
                          ),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      Icon(
                        Iconsax.timer_1_linear,
                        color: theme.colorScheme.primary,
                        size: 25,
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      style: buttonStyle,
                      onPressed: isLoading
                          ? null
                          : () async => await _sendOtp(),
                      child: Text(
                        'send_otp'.tr,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: isLoading
                              ? theme.colorScheme.secondary
                              : theme.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ],
    );
  }
}
