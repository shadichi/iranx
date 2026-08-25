// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../controllers/assets_controller.dart';
import '../controllers/theme_controller.dart';
import '/../res/assets.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/app_bar_icon/profile_icon.dart';
import 'app_bar_icon/support_icon.dart';
import 'common/bottom_appbar_section.dart';
import 'common/custom_back_button.dart';

class MainAppBarSection extends StatefulWidget implements PreferredSizeWidget {
  final String? title;
  final bool needSupport;
  final bool needProfile;
  final BuildContext context;

  //usage: should send 2 of this if you need back button
  final bool needBackButton;
  final VoidCallback? onTap;

  final bool isLoading;

  final RxBool? rxLoading;

  final Color? backgroundColor;

  //use for padding between title and back button
  final double? titleSpacing;

  const MainAppBarSection({
    super.key,
    this.title,
    this.needProfile = false,
    this.needSupport = false,
    this.needBackButton = false,
    this.onTap,
    this.isLoading = false,
    this.rxLoading,
    this.backgroundColor,
    required this.context,
    this.titleSpacing,
  });

  @override
  State<MainAppBarSection> createState() => _MainAppBarSectionState();

  @override
  Size get preferredSize =>
      Size.fromHeight(MediaQuery.of(context).viewPadding.top + 60);
}

class _MainAppBarSectionState extends State<MainAppBarSection> {
  ThemeController themeController = Get.find<ThemeController>(
    tag: AllControllersKey.themeControllerKey,
  );

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var height = MediaQuery.of(widget.context).viewPadding.top + 60;

    return PreferredSize(
      preferredSize: Size.fromHeight(height),
      child: SizedBox(
        height: height,
        child: AppBar(
          title: FittedBox(
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                widget.title != null
                    ? Text(
                        widget.title ?? "",
                        style: theme.textTheme.titleMedium!.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      )
                    : SvgPicture.asset(
                        Get.find<AssetsController>(
                          tag: AllControllersKey.assetsControllerKey,
                        ).getAsset(
                          themeController.currentTheme == ThemeMode.light
                              ? Assets.of(
                                  context,
                                ).images.svgs.irx_main_logo_light_svg
                              : Assets.of(
                                  context,
                                ).images.svgs.irx_main_logo_black_svg,
                        ),
                      ),
              ],
            ),
          ),
          backgroundColor: widget.backgroundColor,
          titleSpacing: widget.titleSpacing,
          forceMaterialTransparency: true,
          actions: [
            Row(
              children: [
                if (widget.needProfile) const ProfileIcon(),
                if (widget.needSupport) const SupportIcon(),
              ],
            ),
          ],
          automaticallyImplyLeading: widget.needBackButton,
          leading: widget.needBackButton
              ? CustomBackButton(onTap: widget.onTap ?? () {})
              : null,
          bottom: BottomAppBarSection(
            isDivider: true,
            isLoading: widget.isLoading,
            rxLoading: widget.rxLoading,
          ),
        ),
      ),
    );
  }
}
