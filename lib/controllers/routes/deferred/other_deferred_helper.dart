// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../res/enum/crypto_sort_types.dart';
import '/../screens/faq/faq_screen.dart' deferred as faq_screen;
import '/../screens/intro_screen.dart' deferred as intro_screen;
import '/../screens/main/market_body.dart' deferred as market_body;
import '/../screens/mashe_screen.dart' deferred as mashe_screen;
import '/../screens/page_not_found_screen.dart' deferred as not_found_screen;
import 'deferred_loader_helper.dart';

import '/../screens/crypto/discount_crypto_screen.dart'
    deferred as discount_crypto_screen;

class OtherDeferredHelper {
  final cryptoDiscountScreen = DeferredLoader<DiscountCryptoScreenFactory>(
    () => discount_crypto_screen.loadLibrary(),
    () =>
        ({String? source, String? symbol, bool? didPaymentFailed}) =>
            discount_crypto_screen.DiscountCryptoScreen(
              source: source,
              symbol: symbol,
              didPaymentFailed: didPaymentFailed,
            ),
  );

  final faqScreen = DeferredLoader<FAQScreenFactory>(
    () => faq_screen.loadLibrary(),
    () =>
        ({String? source}) => faq_screen.FAQScreen(source: source),
  );

  final introScreen = DeferredLoader(
    () => intro_screen.loadLibrary(),
    () =>
        ({String? source}) => intro_screen.IntroScreen(),
  );

  final marketBody = DeferredLoader<MarketBodyFactory>(
    () => market_body.loadLibrary(),
    () =>
        ({String? sortType, Key? key}) => market_body.MarketBody(
          key: ValueKey(sortType),
          sortType: stringToCryptoSortTypes(sortType),
        ),
  );

  final masheScreen = DeferredLoader(
    () => mashe_screen.loadLibrary(),
    () =>
        ({String? source}) => mashe_screen.MasheScreen(),
  );

  final notFoundScreen = DeferredLoader(
    () => not_found_screen.loadLibrary(),
    () =>
        ({String? source}) => not_found_screen.PageNotFoundScreen(),
  );
}

typedef DiscountCryptoScreenFactory =
    Widget Function({String? source, String? symbol, bool? didPaymentFailed});

typedef FAQScreenFactory = Widget Function({String? source});

typedef MarketBodyFactory = Widget Function({String? sortType, Key? key});
