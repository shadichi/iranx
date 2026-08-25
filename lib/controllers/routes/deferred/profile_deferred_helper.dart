// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../screens/profile/profile_screen.dart' deferred as profile_screen;
import '/../screens/profile/referrals_screen.dart' deferred as referrals_screen;
import 'deferred_loader_helper.dart';

// authorization deferred imports
import 'package:authorization_kyc/screen/authorization_screen.dart'
    deferred as authorization_screen;

import '/../screens/swap/swap_history_screen.dart'
    deferred as swap_history_screen;

import '/../screens/swap/swap_history_details_screen.dart'
    deferred as swap_history_details_screen;

import '/../screens/term_and_condition/terms_and_conditions_screen.dart'
    deferred as terms_and_conditions_screen;

import '/../screens/profile/account_information_screen.dart'
    deferred as account_information_screen;

import '/../screens/profile/account_security_screen.dart'
    deferred as account_security_screen;

import '/../screens/profile/bank_cards_screen.dart'
    deferred as bank_cards_screen;

import '/../screens/profile/profile_crypto_wallets_screen.dart'
    deferred as profile_crypto_wallets_screen;

import '/../screens/profile/received_factors_screen.dart'
    deferred as received_factors_screen;

class ProfileDeferredHelper {
  final profile = DeferredLoader<ProfileScreenFactory>(
    () => profile_screen.loadLibrary(),
    () =>
        ({String? source}) => profile_screen.ProfileScreen(source: source),
  );

  final authorizationScreen = DeferredLoader(
    () => authorization_screen.loadLibrary(),
    () =>
        () => authorization_screen.AuthorizationScreen(),
  );

  final swapHistoryScreen = DeferredLoader<SwapHistoryScreenFactory>(
    () => swap_history_screen.loadLibrary(),
    () =>
        ({String? source}) =>
            swap_history_screen.SwapHistoryScreen(source: source),
  );

  final swapHistoryDetailScreen =
      DeferredLoader<SwapHistoryDetailScreenFactory>(
        () => swap_history_details_screen.loadLibrary(),
        () =>
            ({String? source, required String id}) =>
                swap_history_details_screen.SwapHistoryDetailsScreen(
                  source: source,
                  id: id,
                ),
      );

  final termAndConditionScreen =
      DeferredLoader<TermsAndConditionsScreenFactory>(
        () => terms_and_conditions_screen.loadLibrary(),
        () =>
            ({String? source}) =>
                terms_and_conditions_screen.TermsAndConditionsScreen(
                  source: source,
                ),
      );

  final accountInformationScreen = DeferredLoader(
    () => account_information_screen.loadLibrary(),
    () =>
        () => account_information_screen.AccountInformationScreen(),
  );

  final accountSecurityScreen = DeferredLoader(
    () => account_security_screen.loadLibrary(),
    () =>
        () => account_security_screen.AccountSecurityScreen(),
  );

  final bankCardsScreen = DeferredLoader<BankCardsScreenFactory>(
    () => bank_cards_screen.loadLibrary(),
    () =>
        ({String? source}) => bank_cards_screen.BankCardsScreen(source: source),
  );

  final cryptoWalletScreen = DeferredLoader(
    () => profile_crypto_wallets_screen.loadLibrary(),
    () =>
        () => profile_crypto_wallets_screen.ProfileCryptoWalletsScreen(),
  );

  final receivedFactorScreen = DeferredLoader(
    () => received_factors_screen.loadLibrary(),
    () =>
        () => received_factors_screen.ReceivedFactorsScreen(),
  );

  final referralScreen = DeferredLoader<ReferralsScreenFactory>(
    () => referrals_screen.loadLibrary(),
    () =>
        ({String? source}) => referrals_screen.ReferralsScreen(source: source),
  );
}

typedef SwapHistoryDetailScreenFactory =
    Widget Function({String? source, required String id});

typedef ProfileScreenFactory = Widget Function({String? source});

typedef ReferralsScreenFactory = Widget Function({String? source});

typedef BankCardsScreenFactory = Widget Function({String? source});

typedef SwapHistoryScreenFactory = Widget Function({String? source});

typedef TermsAndConditionsScreenFactory = Widget Function({String? source});
