// Project imports:
import '../models/market.dart';

enum MarketSlugs { c, m, g, s, w, unsupported }

enum MarketNames { cafeBazaar, mayket, googlePlay, sibApp, webApp, unsupported }

/*MarketNames marketSlugToNameMapper(MarketSlugs slug) {
  switch (slug) {
    case MarketSlugs.c:
      return MarketNames.cafeBazaar;
    case MarketSlugs.m:
      return MarketNames.mayket;
    case MarketSlugs.g:
      return MarketNames.googlePlay;
    case MarketSlugs.s:
      return MarketNames.sibApp;
  }
}*/
Market getMarket(MarketSlugs slug) {
  switch (slug) {
    case MarketSlugs.c:
      return cafeBazaar;
    case MarketSlugs.m:
      return mayket;
    case MarketSlugs.g:
      return googlePlay;
    case MarketSlugs.s:
      return sibApp;
    case MarketSlugs.w:
      return webApp;
    default:
      return googlePlay;
  }
}

MarketSlugs stringToMarketSlugMapper(String slugString) {
  switch (slugString) {
    case 'c':
      return MarketSlugs.c;
    case 'm':
      return MarketSlugs.m;
    case 'g':
      return MarketSlugs.g;
    case 's':
      return MarketSlugs.s;
    case 'w':
      return MarketSlugs.w;
    default:
      return MarketSlugs.g;
  }
}
