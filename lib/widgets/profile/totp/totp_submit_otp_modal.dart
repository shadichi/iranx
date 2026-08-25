// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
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
import '/../res/key/all_controllers_key.dart';

class TotpSubmitOtpModal extends StatefulWidget {
  const TotpSubmitOtpModal({super.key});

  @override
  State<TotpSubmitOtpModal> createState() => _TotpSubmitOtpModalState();
}

class _TotpSubmitOtpModalState extends State<TotpSubmitOtpModal> {
  AuthOController authOController = Get.find(
    tag: AllControllersKey.authOControllerKey,
  );

  TotpController totpController = Get.find(
    tag: AllControllersKey.totpControllerKey,
  );

  TextEditingController codeController = TextEditingController();

  bool isLoading = false;
  bool verificationCodeSent = false;

  // Timer variables
  int countDown = 0;
  bool isTimerVisible = true;
  Timer timer = Timer(const Duration(seconds: 1), () {});

  void _startTimer() {
    const oneSec = Duration(seconds: 1);

    countDown = 120;

    timer = Timer.periodic(oneSec, (Timer timer) {
      setState(() {
        if (countDown <= 0) {
          isTimerVisible = false;
          timer.cancel();
        } else {
          //update countDown in UI
          countDown--;
        }
      });
    });
  }

  Future<void> _generateOtp() async {
    setState(() => isLoading = true);

    bool result = await totpController.generateOtp(
      phoneNumber: (authOController.authOStatus?.mobile ?? '').toEnglishDigit(),
    );

    if (result) {
      setState(() {
        isTimerVisible = true;
        verificationCodeSent = true;
        _startTimer();
      });
    } else {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: totpController.apiMessage,
      );
    }
    setState(() => isLoading = false);
  }

  Future<void> _generateSetup() async {
    if (codeController.text.length < 6) {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: 'otp_code_should_contains_six_number'.tr,
      );

      return;
    }

    setState(() => isLoading = true);

    bool result = await totpController.generateSetup(
      otp: codeController.text.toEnglishDigit(),
      phoneNumber: (authOController.authOStatus?.mobile ?? '').toEnglishDigit(),
    );

    if (result && mounted) {
      AppNavigator.pop(result: true);
    } else {
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: totpController.apiMessage,
      );
    }

    setState(() => isLoading = false);
  }

  void handleButtonClicked() async {
    if (!verificationCodeSent) {
      await _generateOtp();
    } else {
      await _generateSetup();
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    double width = SizeController().getWidthOfScreen(context);

    return ListView(
      shrinkWrap: true,
      children: [
        if (isLoading) ...[
          const LinearProgressIndicator(),
        ] else ...[
          const SizedBox(height: 4),
        ],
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
              if (!verificationCodeSent) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'login_with_two_factor_authentication'.tr,
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ],
              if (verificationCodeSent) ...[
                const SizedBox(height: 24),
                Text(
                  'wallet_withdrawal_security_verification_code_text'.trParams({
                    'mobile': TextsController().convertDigitsByLocale(
                      authOController.authOStatus?.mobile ?? '',
                    ),
                  }),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 24),
                CustomTextField(
                  labelText: 'verification_code'.tr,
                  parentContext: context,
                  keyboardType: TextInputType.number,
                  controller: codeController,
                  maxLength: 6,
                  onSubmitted: (value) => isLoading || !isTimerVisible
                      ? null
                      : handleButtonClicked(),
                  suffixIcon: isTimerVisible
                      ? Row(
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
                                  TimerController().minutesDisplayString(
                                    countDown,
                                  ),
                                ),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.primary,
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
                                  TimerController().secondsDisplayString(
                                    countDown,
                                  ),
                                ),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        )
                      : IconButton(
                          onPressed: _generateOtp,
                          icon: Icon(
                            Icons.refresh,
                            color: theme.colorScheme.primary,
                            size: 25,
                          ),
                        ),
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 27),
              ] else ...[
                const SizedBox(height: 16),
                Text(
                  'login_security_description'.tr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(height: 21),
              ],
              SizedBox(
                width: width,
                height: 48,
                child: FilledButton(
                  style: buttonStyle,
                  onPressed: isLoading || !isTimerVisible
                      ? null
                      : handleButtonClicked,
                  child: Text('next_step'.tr),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ],
    );
  }
}
