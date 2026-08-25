// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:authorization_kyc/authorization_kyc.dart' as kyc;
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../models/alert/alert_type.dart';
import '../../models/authorization/autho_doc.dart';
import '../../res/enum/alert_types.dart';
import '../../res/enum/status_types.dart';
import '../../widgets/alert/custom_alert.dart';
import '../../widgets/profile/account_information/account_info_item.dart';
import '/../controllers/authorization/autho_controller.dart';
import '/../controllers/profile/profile_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/shimmer/account_information_screen_shimmer.dart';

class AccountInformationScreen extends StatefulWidget {
  const AccountInformationScreen({super.key});

  @override
  State<AccountInformationScreen> createState() =>
      _AccountInformationScreenState();
}

class _AccountInformationScreenState extends State<AccountInformationScreen> {
  bool isLoading = true;
  bool isFailed = false;

  String? nationalCardText;

  ProfileController profileController = Get.find(
    tag: AllControllersKey.profileControllerKey,
  );

  AuthOController authOController = Get.find(
    tag: AllControllersKey.authOControllerKey,
  );

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await fetchIdentityInfo();
    });
    super.initState();
  }

  Future<void> fetchIdentityInfo() async {
    setState(() {
      isLoading = true;
      isFailed = false;
    });

    await Future.wait([
      profileController.getProfileIdentityInfo(needRefresh: true),
      // to update autho status and check is authorization completed
      authOController.getAuthOStatusRelatedVars(
        needRefresh: true,
        needToCheckForCompleteAuthO: true,
      ),
    ]).then((results) {
      isFailed =
          !results[0] && !results[1] && profileController.identityInfo == null;
    });

    setNationalCodeIfVerified();

    setState(() {
      isLoading = false;
    });
  }

  void setNationalCodeIfVerified() {
    AuthODoc? nationalCard = authOController.authOStatus?.docs.firstWhereOrNull(
      (AuthODoc element) =>
          element.type == kyc.AuthorizationSteps.identityInformation,
    );

    if (nationalCard != null &&
        nationalCard.status.status == StatusFlags.verify) {
      nationalCardText = nationalCard.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      appBarText: 'account_information'.tr,
      appBarBottomDivider: true,
      isContentFailed: isFailed,
      errorBuilder: (context) => CustomErrorWidget(
        onRetry: () async {
          await fetchIdentityInfo();
        },
      ),
      isContentLoading: isLoading,
      onRefresh: () async => await fetchIdentityInfo(),
      loadingBuilder: (context) {
        return const AccountInformationScreenShimmer();
      },
      bodyBuilder: (context) {
        return ListView(
          shrinkWrap: true,
          padding: globalMargin * 5,
          children: [
            const SizedBox(height: 26),
            AccountInfoItem(
              title: 'first_name'.tr,
              value: profileController.identityInfo?.firstName ?? '-',
            ),
            const SizedBox(height: 27),
            AccountInfoItem(
              title: 'last_name'.tr,
              value: profileController.identityInfo?.lastName ?? '-',
            ),
            const SizedBox(height: 27),
            if (nationalCardText != null) ...[
              AccountInfoItem(
                title: 'national_code'.tr,
                value: TextsController().convertDigitsByLocale(
                  nationalCardText ?? '',
                ),
              ),
              const SizedBox(height: 27),
            ],
            AccountInfoItem(
              title: 'birth_date'.tr,
              value: authOController.authOStatus!.birthDate == null
                  ? '-'
                  : TextsController().convertDigitsByLocale(
                      authOController.authOStatus!.birthDate!.toPersianDateStr(
                        strMonth: true,
                      ),
                    ),
            ),
            const SizedBox(height: 27),
            AccountInfoItem(
              title: 'mobile_number'.tr,
              value: TextsController().convertDigitsByLocale(
                profileController.identityInfo?.mobile ?? '-',
              ),
            ),
            const SizedBox(height: 27),
            AccountInfoItem(
              title: 'email'.tr,
              value: profileController.identityInfo?.email ?? '-',
            ),
            const SizedBox(height: 30),
            Obx(
              () => authOController.authorizationCompleted.value
                  ? const SizedBox.shrink()
                  : CustomAlert(
                      alertType: AlertType(
                        type: AlertTypes.warning,
                        alertTitle: 'complete_authorization'.tr,
                        alertDesc: 'fill_autho_alert_desc'.tr,
                        button: 'authorization'.tr,
                      ),
                      needIcon: false,
                      needTitle: false,
                      onTap: () {
                        authOController.navigateToAuthorizationScreen(
                          source: AppNavigator.getCurrentUrl(),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
