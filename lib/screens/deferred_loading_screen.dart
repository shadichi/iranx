// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../controllers/routes/app_navigator.dart';
import '../models/route/routes_name.dart';
import '../widgets/common/custom_scaffold.dart';
import '../widgets/common/spin_kit_three_bounce.dart';

class DeferredLoadingScreen extends StatelessWidget {
  final String? source;
  const DeferredLoadingScreen({super.key, this.source});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return CustomScaffold(
      appBarBackButtonTap: () =>
          AppNavigator.go(route: source ?? "/${RoutesName.homeScreen}"),
      bodyBuilder: (context) => Container(
        color: theme.colorScheme.surface,
        child: Center(
          child: SpinKitThreeBounce(color: theme.colorScheme.primary, size: 24),
        ),
      ),
    );
  }
}
