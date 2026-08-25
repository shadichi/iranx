// Project imports:
import '../global_configs.dart';
import '../res/market_names.dart';

class Market {
  final MarketNames marketName;
  final MarketSlugs marketSlug;
  final String marketBaseUrl;
  final bool needsExternalPayment;

  Market({
    required this.marketName,
    required this.marketSlug,
    required this.marketBaseUrl,
    this.needsExternalPayment = false,
  });

  @override
  String toString() => 'Market: $marketName';
}

Market googlePlay = Market(
  marketName: MarketNames.googlePlay,
  marketSlug: MarketSlugs.g,
  marketBaseUrl: "https://play.google.com/store/apps/details?id=",
);

Market mayket = Market(
  marketName: MarketNames.mayket,
  marketSlug: MarketSlugs.m,
  marketBaseUrl: "https://myket.ir/app/",
);

Market cafeBazaar = Market(
  marketName: MarketNames.cafeBazaar,
  marketSlug: MarketSlugs.c,
  marketBaseUrl: "https://cafebazaar.ir/app/?id=",
  needsExternalPayment: true,
);

Market sibApp = Market(
  marketName: MarketNames.sibApp,
  marketSlug: MarketSlugs.s,
  marketBaseUrl: "sibappnew://application?id=",
);

Market webApp = Market(
  marketName: MarketNames.webApp,
  marketSlug: MarketSlugs.w,
  marketBaseUrl: nullString,
  needsExternalPayment: true,
);

Market unSupported = Market(
  marketName: MarketNames.unsupported,
  marketSlug: MarketSlugs.unsupported,
  marketBaseUrl: nullString,
);

List<Market> availableMarkets = [
  googlePlay,
  mayket,
  cafeBazaar,
  sibApp,
  webApp,
];
