// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../deferred/deferred_loader_helper.dart';
import '../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';

class SupportScreenRoute {
  GoRoute createSupportRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data (source route)
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        final String? source = sourceRoute['source'] as String?;

        return DeferredLoaderHelper.supportScreen.ticketListScreen.build(
          builder: (ctor) => ctor(source: source),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'tickets'.tr,
    );

    return GoRoute(
      parentNavigatorKey: RouteHelper.globalNavigatorKey,
      path: '/${RoutesName.ticketsScreen}',
      name: RoutesName.ticketsScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      routes: [_createTicketDetailsRoute(), _createNewTicketRoute()],
    );
  }

  GoRoute _createTicketDetailsRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        String ticketId = state.pathParameters['ticketId'] ?? '';

        // Extract the extra data (source route)
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        final String? source = sourceRoute['source'] as String?;

        return DeferredLoaderHelper.supportScreen.ticketDetailsScreen.build(
          builder: (ctor) => ctor(ticketId: ticketId, source: source),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'ticket_details'.tr,
    );

    return GoRoute(
      parentNavigatorKey: RouteHelper.globalNavigatorKey,
      path: '${RoutesName.ticketDetailsScreen}/:ticketId',
      name: RoutesName.ticketDetailsScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      redirect: (context, state) {
        if (state.pathParameters['ticketId'] == null ||
            state.pathParameters['ticketId']!.isEmpty) {
          return '/${RoutesName.ticketsScreen}';
        } else {
          return null;
        }
      },
    );
  }

  GoRoute _createNewTicketRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data (source route)
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        final String? source = sourceRoute['source'] as String?;

        return DeferredLoaderHelper.supportScreen.newTicketScreen.build(
          builder: (ctor) => ctor(source: source),
          loading: DeferredLoadingScreen(source: source),
        );
      },
      tabName: 'new_ticket'.tr,
    );

    return GoRoute(
      parentNavigatorKey: RouteHelper.globalNavigatorKey,
      path: RoutesName.newTicketScreen,
      name: RoutesName.newTicketScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
    );
  }
}
