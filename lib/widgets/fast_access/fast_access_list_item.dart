// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../controllers/authentication/auth_controller.dart';
import '/../global_configs.dart';
import '/../models/fast_access.dart';
import '/../res/key/all_controllers_key.dart';

class FastAccessListItem extends StatelessWidget {
  final FastAccess fastAccess;

  const FastAccessListItem({super.key, required this.fastAccess});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    AuthController authController = Get.find(
      tag: AllControllersKey.authControllerKey,
    );

    return InkWell(
      borderRadius: globalBorderRadius * 2,
      splashColor: theme.colorScheme.primaryContainer,
      highlightColor: theme.colorScheme.primaryContainer,
      onTap: fastAccess.checkEnable
          ? null
          : () {
              if (fastAccess.needAuth && !authController.isAuth) {
                authController.navigateToAuthScreen(context: context);
              } else {
                fastAccess.onTap(context);
              }
            },
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: fastAccess.checkEnable ? 0.3 : 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(fastAccess.icon, color: theme.colorScheme.outline, size: 24),
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(
                  child: Text(
                    fastAccess.type.name.tr,
                    style: theme.textTheme.labelMedium,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
