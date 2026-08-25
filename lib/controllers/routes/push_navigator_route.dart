// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:go_router/go_router.dart';

// Project imports:
import '../../res/common/universal_converter.dart';
import '/../models/route/routes_name.dart';
import 'route_helper.dart';

class PushNavigatorRoute {
  GoRoute createPushNavigatorRoute() {
    return GoRoute(
      path: '/${RoutesName.pushNavigatorRoute}/:id',
      name: RoutesName.pushNavigatorRoute,
      pageBuilder: (BuildContext context, GoRouterState state) {
        final extra = state.extra as Map<String, dynamic>;
        final widget = extra['widget'];
        final withTransition = DynamicConverter.toBoolValue(
          extra['withTransition'],
        );

        if (withTransition) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: widget,
            fullscreenDialog: true,
            maintainState: true,
            transitionDuration: const Duration(milliseconds: 300),
            transitionsBuilder: RouteHelper.topLevelSlideTransition,
          );
        } else {
          return MaterialPage(key: state.pageKey, child: widget);
        }
      },
    );
  }
}
