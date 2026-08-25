// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../controllers/profile/profile_controller.dart';
import '/../global_configs.dart';
import '/../res/key/all_controllers_key.dart';

class ProfileItemSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool needAuthToEnableTap;
  final VoidCallback? onTap;
  final Widget? badge;
  final Future Function()? getIdentity;

  const ProfileItemSection({
    super.key,
    this.badge,
    this.needAuthToEnableTap = true,
    required this.icon,
    required this.title,
    required this.onTap,
    this.getIdentity,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    final bool isDisabled = onTap == null;
    ProfileController profileController = Get.find(
      tag: AllControllersKey.profileControllerKey,
    );

    return InkWell(
      splashColor: Colors.transparent,
      onTap: !profileController.authController.isAuth && needAuthToEnableTap
          ? () => profileController.authController.navigateToAuthScreen(
              context: context,
              actionOnCloseLogin: (value) async {
                if (getIdentity != null) {
                  await getIdentity!();
                }
              },
            )
          : onTap,
      child: Padding(
        padding: globalMarginAll * 4,
        child: Row(
          children: [
            const SizedBox(width: 2),
            Icon(
              icon,
              size: 24,
              color: isDisabled
                  ? theme.colorScheme.outlineVariant
                  : theme.colorScheme.outline,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: isDisabled
                    ? theme.textTheme.bodyLarge!.copyWith(
                        color: theme.colorScheme.outlineVariant,
                      )
                    : theme.textTheme.bodyLarge,
              ),
            ),
            if (badge != null) ...[const SizedBox(width: 12), badge!],
          ],
        ),
      ),
    );
  }
}
