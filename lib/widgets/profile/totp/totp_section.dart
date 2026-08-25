// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/assets_controller.dart';
import '../../../controllers/profile/totp_controller.dart';
import '../../../controllers/utils/size_controller.dart';
import '../../../global_configs.dart';
import '../../../res/assets.dart';
import '../../../res/enum/custom_snackbar_position.dart';
import '../../../res/enum/status_types.dart';
import '../../../res/key/all_controllers_key.dart';
import '../../common/custom_error_widget.dart';
import '../../common/custom_modal_bottom_sheet.dart';
import '../../common/custom_status_section.dart';
import '../../common/snack_bars.dart';
import '../../shimmer/base/custom_shimmer.dart';
import 'totp_deactivate_modal.dart';
import 'totp_qr_modal.dart';
import 'totp_submit_otp_modal.dart';

class TotpSection extends StatefulWidget {
  final TotpController totpController;
  const TotpSection({super.key, required this.totpController});

  @override
  State<TotpSection> createState() => _TotpSectionState();
}

class _TotpSectionState extends State<TotpSection> {
  AssetsController assetsController = Get.find(
    tag: AllControllersKey.assetsControllerKey,
  );

  bool isLoading = true;
  bool isFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchTotpStatus();
    });
  }

  Future<void> _fetchTotpStatus() async {
    setState(() {
      isLoading = true;
      isFailed = false;
    });

    bool result = await widget.totpController.isTotpActive();

    if (!result) {
      setState(() => isFailed = true);
      showSnackBar(
        title: 'error'.tr,
        type: SnackBarType.fail,
        message: widget.totpController.apiMessage,
      );
    }

    setState(() => isLoading = false);
  }

  Future<void> _onTotpSectionTap() async {
    if (widget.totpController.totpStatus.value?.status ==
        StatusFlags.inactive) {
      CustomModalBottomSheet(
        bottomSheetModal: const TotpSubmitOtpModal(),
        actionOnCloseModal: (result) async {
          if (result != null && result) {
            // If the result was true, show the qr code modal to activate totp
            CustomModalBottomSheet(
              bottomSheetModal: const TotpQRModal(),
              actionOnCloseModal: (value) async {
                // Refetch the totp status
                await _fetchTotpStatus();
              },
            ).openBottomSheet(context: context);
          } else {
            // Refetch the totp status
            await _fetchTotpStatus();
          }
        },
      ).openBottomSheet(context: context);
    } else {
      // if active, show the deactivate modal
      CustomModalBottomSheet(
        bottomSheetModal: const TotpDeactivateModal(),
        actionOnCloseModal: (value) async {
          await _fetchTotpStatus();
        },
      ).openBottomSheet(context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return Column(
      children: [
        const SizedBox(height: 16),
        if (isLoading) ...[
          CustomShimmer(
            child: Container(
              height: 152,
              width: width,
              decoration: BoxDecoration(
                borderRadius: globalBorderRadius * 1.5,
                color: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
        ] else if (isFailed) ...[
          SizedBox(
            width: width,
            height: 152,
            child: CustomErrorWidget(
              onRetry: _fetchTotpStatus,
              ignoreHeightParameter: false,
            ),
          ),
        ] else ...[
          InkWell(
            splashColor: theme.colorScheme.primary.withValues(alpha: 0.11),
            highlightColor: theme.colorScheme.primary.withValues(alpha: 0.11),
            borderRadius: globalBorderRadius * 2,
            onTap: _onTotpSectionTap,
            child: Stack(
              alignment: Alignment.topLeft,
              children: [
                Container(
                  width: width,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.03),
                    borderRadius: globalBorderRadius * 2,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 28),
                      SvgPicture.asset(
                        assetsController.getAsset(
                          Assets.of(context).images.svgs.user_tick_svg,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'security_login'.tr,
                        style: theme.textTheme.labelLarge,
                      ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
                if (widget.totpController.totpStatus.value != null)
                  Padding(
                    padding: globalMarginAll * 2,
                    child: CustomStatusSection(
                      status: widget.totpController.totpStatus.value!,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
