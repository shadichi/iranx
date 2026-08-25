// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../../controllers/routes/app_navigator.dart';
import '../../../res/common/button_style.dart';
import '/../global_configs.dart';

class ConfirmTerminateSessionModal extends StatefulWidget {
  final Future<void> Function() terminateSession;

  const ConfirmTerminateSessionModal({
    super.key,
    required this.terminateSession,
  });

  @override
  State<ConfirmTerminateSessionModal> createState() =>
      _ConfirmTerminateSessionModalState();
}

class _ConfirmTerminateSessionModalState
    extends State<ConfirmTerminateSessionModal> {
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Padding(
      padding: globalMargin * 4,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('terminate_session'.tr, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'are_you_sure_to_terminate_session'.tr,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: buttonStyle,
                  onPressed: () {
                    AppNavigator.pop();
                  },
                  child: Text('refuse'.tr),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  style: buttonStyle.copyWith(
                    side: WidgetStateProperty.all<BorderSide>(
                      BorderSide(color: theme.colorScheme.primary),
                    ),
                  ),
                  onPressed: () {
                    AppNavigator.pop();
                    widget.terminateSession();
                  },
                  child: Text('yes'.tr),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
