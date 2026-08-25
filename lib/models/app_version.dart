// Project imports:
import 'market.dart';

class AppVersion {
  final Market market;
  final String version;

  AppVersion({required this.market, required this.version});

  /// to String
  /// returns a string representation of the AppVersion object
  @override
  String toString() {
    return 'AppVersion(market: ${market.toString()}, version: $version)';
  }
}
