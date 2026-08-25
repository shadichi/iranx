// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../controllers/assets_controller.dart';
import '../../../controllers/profile/session_controller.dart';
import '../../../controllers/utils/text_controller.dart';
import '../../../models/session.dart';
import '../../../res/common/color_scheme_finder.dart';
import '../../../res/enum/custom_snackbar_position.dart';
import '../../../res/enum/sessions/browser_type.dart';
import '../../../res/enum/sessions/client_type.dart';
import '../../../res/enum/sessions/os_type.dart';
import '../../../res/key/all_controllers_key.dart';
import '../../common/custom_modal_bottom_sheet.dart';
import '../../common/snack_bars.dart';
import '/../global_configs.dart';
import '/../res/assets.dart';
import '/../res/iconsax.dart';
import 'confirm_terminate_session_modal.dart';

class SessionItem extends StatefulWidget {
  final Session session;
  final bool isActiveSession;
  final Function afterTerminateSession;

  const SessionItem({
    super.key,
    required this.session,
    required this.isActiveSession,
    required this.afterTerminateSession,
  });

  @override
  State<SessionItem> createState() => _SessionItemState();
}

class _SessionItemState extends State<SessionItem> {
  SessionController sessionController = Get.find(
    tag: AllControllersKey.sessionControllerKey,
  );
  AssetsController assetsController = Get.find(
    tag: AllControllersKey.assetsControllerKey,
  );

  String? sessionIcon;

  // Base on client type change the image url
  void _getSessionIcon() {
    switch (widget.session.clientType) {
      case ClientType.PWA:
        sessionIcon = assetsController.getAsset(
          Assets.of(context).images.svgs.sessions.pwa_svg,
        );
        break;
      case ClientType.APP:
        _resolveOsIcon();
        break;
      case ClientType.WEB:
        _resolveBrowserIcon();
        break;
      case ClientType.UNKNOWN:
        sessionIcon = null;
        break;
    }

    setState(() {});
  }

  void _resolveOsIcon() {
    switch (widget.session.osType) {
      case OsType.WINDOWS:
      case OsType.WINDOWS_NT:
        sessionIcon = assetsController.getAsset(
          Assets.of(context).images.svgs.sessions.edge_svg,
        );
      case OsType.ANDROID:
        sessionIcon = assetsController.getAsset(
          Assets.of(context).images.svgs.sessions.android_svg,
        );
      case OsType.IOS:
      case OsType.OS_X:
      case OsType.MACOS:
      case OsType.MAC_OS_X:
      case OsType.IPHONE_OS:
        sessionIcon = assetsController.getAsset(
          Assets.of(context).images.svgs.sessions.apple_svg,
        );
      case OsType.LINUX:
        sessionIcon = assetsController.getAsset(
          Assets.of(context).images.svgs.sessions.linux_svg,
        );
      case OsType.CR_OS:
        sessionIcon = assetsController.getAsset(
          Assets.of(context).images.svgs.sessions.chrome_svg,
        );
      case OsType.UNKNOWN:
        sessionIcon = null;
    }
  }

  void _resolveBrowserIcon() {
    switch (widget.session.browserType) {
      case BrowserType.CHROME:
        sessionIcon = assetsController.getAsset(
          Assets.of(context).images.svgs.sessions.chrome_svg,
        );
      case BrowserType.FIREFOX:
        sessionIcon = assetsController.getAsset(
          Assets.of(context).images.svgs.sessions.firefox_svg,
        );
      case BrowserType.SAFARI:
        sessionIcon = assetsController.getAsset(
          Assets.of(context).images.svgs.sessions.safari_svg,
        );
      case BrowserType.EDGE:
        sessionIcon = assetsController.getAsset(
          Assets.of(context).images.svgs.sessions.edge_svg,
        );
      case BrowserType.OPERA:
        sessionIcon = assetsController.getAsset(
          Assets.of(context).images.svgs.sessions.opera_svg,
        );
      case BrowserType.UNKNOWN:
        sessionIcon = null;
    }
  }

  // Calculate the time like: ۱۴:۲۳ ۱۴۰۳/۰۸/۱۴
  String _formatSessionDateTime() {
    DateTime dateTime = widget.session.createdAt;

    // Format Persian date
    String date = dateTime.toPersianDate();

    // Format time (HH:mm) with intl
    String time = DateFormat("HH:mm").format(dateTime).toPersianDigit();

    // Combine
    return "$date   $time";
  }

  // Terminate function only work in when current session is active more than 3 days
  Future<void> _terminateSession() async {
    sessionController.isTerminateLoading.value = true;

    bool isSuccess = await sessionController.terminateSession(
      sessionId: widget.session.id,
    );

    if (isSuccess) {
      // Fetch list again to reload the values
      await widget.afterTerminateSession();
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: sessionController.apiMessage,
        type: SnackBarType.fail,
      );
    }

    sessionController.isTerminateLoading.value = false;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _getSessionIcon();
    });
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return Column(
      children: [
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(width: 16),
            sessionIcon != null
                ? Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.secondaryContainer.withValues(
                        alpha: 0.5,
                      ),
                    ),
                    padding: globalMargin * 2.5,
                    child: SvgPicture.asset(sessionIcon!),
                  )
                : ClipRRect(
                    borderRadius: globalBorderRadius * 25,
                    child: Image.asset(
                      width: 50,
                      assetsController.getAsset(
                        Assets.of(context).images.default_png,
                      ),
                    ),
                  ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.session.deviceName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    _formatSessionDateTime(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    TextsController().convertDigitsByLocale(
                      widget.session.ipAddress,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.isActiveSession) ...[
              if (widget.session.isCurrent != true) ...[
                IconButton(
                  onPressed: () {
                    CustomModalBottomSheet(
                      bottomSheetModal: ConfirmTerminateSessionModal(
                        terminateSession: _terminateSession,
                      ),
                    ).openBottomSheet(context: context);
                  },
                  icon: Icon(
                    Iconsax.trash_linear,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ] else ...[
              Container(
                decoration: BoxDecoration(
                  color: widget.session.isSuccessfulLogin == true
                      ? ColorSchemeFinder().customColorsFinder().greenContainer
                      : ColorSchemeFinder().customColorsFinder().redContainer,
                  borderRadius: globalBorderRadius,
                  border: Border.all(
                    width: 1,
                    color: widget.session.isSuccessfulLogin == true
                        ? ColorSchemeFinder()
                                  .customColorsFinder()
                                  .greenBorder ??
                              Colors.transparent
                        : ColorSchemeFinder().customColorsFinder().redBorder ??
                              Colors.transparent,
                  ),
                ),
                child: SizedBox(
                  width: 60,
                  child: Padding(
                    padding: globalMargin * 2,
                    child: Column(
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          widget.session.isSuccessfulLogin == true
                              ? 'success'.tr
                              : 'unsuccessful'.tr,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: widget.session.isSuccessfulLogin == true
                                ? theme.colorScheme.onSurface
                                : ColorSchemeFinder()
                                      .customColorsFinder()
                                      .onRedContainer,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(width: 16),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
