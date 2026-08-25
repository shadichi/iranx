// Package imports:
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';

// Project imports:
import '../global_configs.dart';
import '../models/app_version.dart';
import '../res/market_names.dart';
import 'utils/web_url_launcher_controller.dart';

class ConfigController extends GetxController {
  static const String _defaultApplicationPackageName = "com.iranexchange.app";

  AppVersion? _appVersion;

  String _applicationPackageName = _defaultApplicationPackageName;

  AppVersion? get appVersion => _appVersion;

  String get applicationPackageName => _applicationPackageName;

  Future<void> initConfigs() async {
    await Future.wait([getApplicationVersion(), getApplicationPackageName()]);
  }

  static const String _appFullVersionFromEnv = String.fromEnvironment(
    'APP_FULL_VERSION',
    defaultValue: '',
  );

  AppVersion? _parseAppVersion(String fullVersion) {
    String normalizedVersion = fullVersion.trim();
    if (normalizedVersion.isEmpty) return null;

    List<String> versionParts = normalizedVersion.split('-');
    if (versionParts.isEmpty || versionParts.first.isEmpty) return null;

    String appVersion = versionParts.first.split('+').first;
    String marketSlugRaw = versionParts.length > 1 ? versionParts[1] : '';

    MarketSlugs marketSlug = stringToMarketSlugMapper(marketSlugRaw);

    return AppVersion(market: getMarket(marketSlug), version: appVersion);
  }

  // Get current app version without exposing pubspec.yaml in web assets.
  Future<void> getApplicationVersion() async {
    try {
      if (_appFullVersionFromEnv.isNotEmpty) {
        _appVersion = _parseAppVersion(_appFullVersionFromEnv);
        customLogger.debug(
          'APPLICATION VERSION => FROM ENV: $_appFullVersionFromEnv - $_appVersion',
        );

        return;
      }

      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      AppVersion? parsedVersion = _parseAppVersion(
        '${packageInfo.version}+${packageInfo.buildNumber}',
      );

      customLogger.debug(
        'APPLICATION VERSION => FROM PACKAGE INFO: ${packageInfo.version}+${packageInfo.buildNumber} - market is missing :( => ${parsedVersion.toString()}',
      );

      if (parsedVersion != null) {
        _appVersion = parsedVersion;
        return;
      }

      _appVersion = null;
    } catch (error) {
      _appVersion = null;
    }
  }

  //extract package name from packageInfoPlus and save it in _applicationPackageName
  Future<void> getApplicationPackageName() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      _applicationPackageName = packageInfo.packageName;
      customLogger.error('Application package name: $_applicationPackageName');
    } catch (e) {
      _applicationPackageName = _defaultApplicationPackageName;
      customLogger.error(
        'Using default application ID: $_defaultApplicationPackageName',
      );
    }
  }

  Future<void> launchMarket() async {
    await getApplicationPackageName();

    if (_applicationPackageName != nullString) {
      String packageName = _applicationPackageName;

      //TODO: handle IOS default market
      String marketBaseUrl = appVersion?.market.marketBaseUrl ?? nullString;

      String marketUrl;

      if (marketBaseUrl == nullString) {
        marketUrl = "https://iranexchange.com/application/";
      } else {
        marketUrl = marketBaseUrl + packageName;
      }

      WebUrlLauncherController().launchUrlByPlatForm(
        url: marketUrl,
        needLaunchInBrowser: true,
      );
    }
  }
}
