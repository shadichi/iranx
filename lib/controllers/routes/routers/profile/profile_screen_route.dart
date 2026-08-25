// Package imports:
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../deferred/deferred_loader_helper.dart';
import '../../route_helper.dart';
import '/../models/route/routes_name.dart';
import '/../screens/deferred_loading_screen.dart';
import 'account_information_screen_route.dart';
import 'account_security_screen_route.dart';
import 'authorization_screen_route.dart';
import 'bank_cards_screen_route.dart';
import 'order_screen_route.dart';
import 'payments_screen_route.dart';
import 'profile_crypto_wallet_route.dart';
import 'received_factor_screen_route.dart';
import 'referrals_screen_route.dart';
import 'swap_history_screen_route.dart';

class ProfileScreenRoute {
  GoRoute createProfileRoute() {
    var builder = RouteHelper.customGoRouterBuilder(
      screen: (GoRouterState state) {
        // Extract the extra data (source route)
        final sourceRoute = state.extra as Map<String, dynamic>? ?? {};
        final String? source = sourceRoute['source'] as String?;

        return DeferredLoaderHelper.profileScreen.profile.build(
          builder: (ctor) => ctor(source: source),
          loading: const DeferredLoadingScreen(),
        );
      },
      tabName: 'account'.tr,
    );

    return GoRoute(
      path: '/${RoutesName.profileScreen}',
      name: RoutesName.profileScreen,
      builder: builder.$1,
      pageBuilder: builder.$2,
      routes: [
        PaymentsScreenRoute().createPaymentsScreenRoute(),
        AuthorizationScreenRoute().createAuthorizationRoute(),
        ReceivedFactorScreenRoute().createReceivedFactorRoute(),
        ProfileCryptoWalletRoute().createProfileWalletRoute(),
        BankCardsScreenRoute().createBankCardsRoute(),
        OrderScreenRoute().createOrderRoute(),
        ReferralsScreenRoute().createReferralsScreenRoute(),
        AccountInformationScreenRoute().createAccountInformationRoute(),
        AccountSecurityScreenRoute().createAccountSecurityScreenRoute(),
        SwapHistoryScreenRoute().createSwapHistoryRoute(),
      ],
    );
  }
}
