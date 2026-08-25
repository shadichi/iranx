// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../../controllers/routes/app_navigator.dart';
import '../../../../models/route/routes_name.dart';
import '../../../../res/common/static_vars.dart';
import '../../../common/dotted_border.dart';
import '../../../support/full_screen_image_slider_screen.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/iconsax.dart';

class ReferralQrCodeSection extends StatelessWidget {
  final String referralCode;

  const ReferralQrCodeSection({super.key, required this.referralCode});

  Future<void> _copyReferralCode(BuildContext context) async {
    await TextsController().copyTextToClipboard(
      '${ReferralUrls.registerUrl}$referralCode',
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: globalBorderRadius * 2,
      ),
      padding: globalMarginAll * 4,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topRight: (globalBorderRadius * 1.5).topRight,
                    ),
                    color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  ),
                  constraints: const BoxConstraints(maxHeight: 71),
                  child: DottedBorder(
                    borderRadius: BorderRadius.only(
                      topRight: (globalBorderRadius * 1.5).topRight,
                    ),
                    color: theme.colorScheme.outline,
                    strokeWidth: 1.0,
                    gap: 5.0,
                    child: Padding(
                      padding: globalMarginAll,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'your_referral_code'.tr,
                            style: theme.textTheme.labelMedium!.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          InkWell(
                            onTap: () => _copyReferralCode(context),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    TextsController().convertDigitsByLocale(
                                      referralCode,
                                    ),
                                    maxLines: 1,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleLarge!.copyWith(
                                      letterSpacing: 3,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Iconsax.copy_linear,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () {
                  AppNavigator.push(
                    id: RoutesName.fullImageSliderScreen,
                    page: FullScreenImageSliderScreen(
                      imageUrls: [
                        ('${ReferralUrls.registerUrl}$referralCode', true),
                      ],
                      currentActiveIndex: 0,
                    ),
                    withTransition: true,
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: (globalBorderRadius * 1.5).topLeft,
                    ),
                    color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  ),
                  constraints: const BoxConstraints(maxHeight: 71),
                  child: DottedBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: (globalBorderRadius * 1.5).topLeft,
                    ),
                    color: theme.colorScheme.outline,
                    strokeWidth: 1.0,
                    gap: 5.0,
                    child: Padding(
                      padding: globalMargin * 5,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            size: 31,
                            Iconsax.scan_barcode_linear,
                            color: theme.colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => _copyReferralCode(context),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  bottomLeft: (globalBorderRadius * 1.5).bottomLeft,
                  bottomRight: (globalBorderRadius * 1.5).bottomRight,
                ),
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
              ),
              child: DottedBorder(
                borderRadius: BorderRadius.only(
                  bottomLeft: (globalBorderRadius * 1.5).bottomLeft,
                  bottomRight: (globalBorderRadius * 1.5).topRight,
                ),
                color: theme.colorScheme.outline,
                strokeWidth: 1.0,
                gap: 5.0,
                child: Padding(
                  padding: globalMarginAll * 4,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${ReferralUrls.registerUrl}$referralCode',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge!.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Icon(
                        Iconsax.copy_linear,
                        color: theme.colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
