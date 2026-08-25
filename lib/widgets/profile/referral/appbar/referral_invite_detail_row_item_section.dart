// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../../../common/spin_kit_three_bounce.dart';
import '/../controllers/utils/text_controller.dart';

class ReferralInviteDetailRowItemSection extends StatelessWidget {
  final String title;
  final String value;
  final TextStyle? titleStyle;
  final TextStyle? valueStyle;
  final bool isTotalInviteLoading;
  final bool isWithdrawableSumLoading;

  const ReferralInviteDetailRowItemSection({
    super.key,
    this.titleStyle,
    this.valueStyle,
    required this.title,
    required this.value,
    required this.isTotalInviteLoading,
    required this.isWithdrawableSumLoading,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style:
                  titleStyle ??
                  theme.textTheme.bodyMedium!.copyWith(
                    color: theme.colorScheme.outline,
                  ),
            ),
            isTotalInviteLoading || isWithdrawableSumLoading
                ? SpinKitThreeBounce(color: theme.colorScheme.primary, size: 13)
                : Text(
                    '${TextsController().convertDigitsByLocale(value.toToman().seRagham())} ${'toman'.tr}',
                    style:
                        valueStyle ??
                        theme.textTheme.bodyMedium!.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                  ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
