// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/profile/support_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/utils/web_url_launcher_controller.dart';
import '../../models/route/routes_name.dart';
import '../../res/common/static_vars.dart';
import '../modal_item_selection.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../global_configs.dart';
import '/../res/iconsax.dart';
import '/../res/key/all_controllers_key.dart';

class SelectSupportModal extends StatefulWidget {
  const SelectSupportModal({super.key});

  @override
  State<SelectSupportModal> createState() => _SelectSupportModalState();
}

class _SelectSupportModalState extends State<SelectSupportModal> {
  SupportController supportController = Get.find(
    tag: AllControllersKey.supportControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return IntrinsicHeight(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 18),
          Padding(
            padding: globalMargin * 4,
            child: Text(
              'choose_your_support_method'.tr,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 20),
          ModalItemSelection(
            onTap: () {
              WebUrlLauncherController().launchUrlByPlatForm(
                url: SupportController().getGoftinoUrl(),
                isGoftino: true,
              );
            },
            icon: Iconsax.messages_3_linear,
            itemTitle: 'online_chat_with_support'.tr,
          ),
          ModalItemSelection(
            onTap: () {
              if (authController.isAuth) {
                AppNavigator.goNamed(
                  routeName: RoutesName.ticketsScreen,
                  extra: {'source': AppNavigator.getCurrentUrl()},
                );
              } else {
                authController.navigateToAuthScreen(context: context);
              }
            },
            needUnreadCount: true,
            icon: Iconsax.sms_linear,
            itemTitle: 'message_to_support'.tr,
          ),
          ModalItemSelection(
            onTap: () {
              //close modal first then navigate to faq screen
              AppNavigator.pop();

              AppNavigator.goNamed(
                routeName: RoutesName.faqScreen,
                extra: {'source': AppNavigator.getCurrentUrl()},
              );
            },
            icon: Iconsax.message_question_linear,
            itemTitle: 'faq'.tr,
          ),
          ModalItemSelection(
            onTap: () {
              supportController.launchNumber(supportPhoneNumber);
            },
            icon: Iconsax.call_linear,
            itemTitle: 'contact_support'.tr,
          ),
        ],
      ),
    );
  }
}
