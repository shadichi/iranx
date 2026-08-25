// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';

// Project imports:
import '../controllers/routes/app_navigator.dart';
import '../controllers/utils/text_controller.dart';
import '../global_configs.dart';
import '../models/strapi/app_warning/warning.dart';
import '../res/common/button_style.dart';
import '../res/common/strapi_styles.dart';

class RouteWarningModal extends StatefulWidget {
  final WarningItem warning;

  const RouteWarningModal({super.key, required this.warning});

  @override
  State<RouteWarningModal> createState() => _RouteWarningModalState();
}

class _RouteWarningModalState extends State<RouteWarningModal> {
  Timer? _timer;

  num _remainingSeconds = 0;

  bool get _canProceed => _remainingSeconds <= 0;

  String get _ctaButtonTitle {
    if (widget.warning.cta != null) {
      String title = widget.warning.cta?.title.trim() ?? '';

      if (title.isNotEmpty) return title;
    }
    return 'close'.tr;
  }

  @override
  void initState() {
    super.initState();
    // Start the timer
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _remainingSeconds = widget.warning.countDown;

    if (_remainingSeconds > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;

        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            _timer?.cancel();
          }
        });
      });
    }
  }

  void _onCtaButtonPressed() {
    if (!_canProceed) return;

    // Pop the current route
    AppNavigator.pop();

    String route = widget.warning.cta?.route.trim() ?? '';

    // Go to the specified route
    if (route.isNotEmpty) AppNavigator.go(route: route);
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return ListView(
      shrinkWrap: true,
      padding: globalMargin * 4,
      children: [
        if (widget.warning.title != null) ...[
          HtmlWidget(
            widget.warning.title!,
            customStylesBuilder: (element) {
              return strapiStyles(element: element, theme: theme);
            },
          ),
          const SizedBox(height: 12),
        ],
        HtmlWidget(
          widget.warning.description,
          customStylesBuilder: (element) {
            return strapiStyles(element: element, theme: theme);
          },
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                style: buttonStyle,
                onPressed: _canProceed ? AppNavigator.pop : null,
                child: Text(
                  _remainingSeconds > 0
                      ? '${'understand'.tr} (${TextsController().convertDigitsByLocale(_remainingSeconds.toString())})'
                      : 'understand'.tr,
                ),
              ),
            ),
            if (widget.warning.cta != null) ...[
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  style: buttonStyle.copyWith(
                    side: WidgetStateProperty.all(
                      _canProceed
                          ? BorderSide(color: theme.colorScheme.primary)
                          : null,
                    ),
                    shape: WidgetStateProperty.all(
                      RoundedRectangleBorder(borderRadius: globalBorderRadius),
                    ),
                  ),
                  onPressed: _canProceed ? _onCtaButtonPressed : null,
                  child: Text(
                    TextsController().convertDigitsByLocale(_ctaButtonTitle),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
