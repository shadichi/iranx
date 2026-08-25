// Dart imports:
import 'dart:async';
import 'dart:convert';

// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import '../models/config.dart';
import '../res/enum/all_config_types.dart';
import '../res/key/all_controllers_key.dart';
import '../res/key/all_storages_key.dart';
import '../widgets/common/custom_modal_bottom_sheet.dart';
import '../widgets/update/after_update_modal.dart';
import '../widgets/update/modal_show_config.dart';
import 'config_controller.dart';
import 'iran_exchange_config_manager.dart';
import 'server_controller.dart';

class VersionController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  ConfigController configController = Get.find(
    tag: AllControllersKey.configControllerKey,
  );

  bool _modalShownThisSession = false;

  Config? _config;

  String? _savedVersion;

  ConfigTypes configType = ConfigTypes.error;

  List<String> _justUpdatedReleaseNotes = [];

  //all getter
  Config? get config => _config;

  Future<void> initConfig() async => await configController.initConfigs();

  //get application config request
  Future<ConfigTypes> getConfig() async {
    //get application version from packageInfo Plus
    await initConfig();

    //if come from iranicard, do not get config
    if (IranExchangeConfigManager.config.isSuperApp) {
      return ConfigTypes.upToDate;
    }

    //get application version from api
    ConfigTypes type = await fetchAppVersion();

    if (type == ConfigTypes.isJustUpdated) {
      await fetchAppVersionJustUpdate();
    }

    return type;
  }

  Future<ConfigTypes> fetchAppVersion() async {
    Completer<ConfigTypes> result = Completer<ConfigTypes>();
    ConfigTypes currentConfigType = ConfigTypes.error;

    // Get saved version of the application
    await getSavedVersion();

    // Just for Android and iOS applications
    if (kIsWeb) {
      result.complete(ConfigTypes.upToDate);
      return result.future;
    }

    String? appVersion = configController.appVersion?.version;
    String? appMarket = configController.appVersion?.market.marketSlug.name;

    if (appVersion == null) {
      result.complete(ConfigTypes.error);
      return result.future;
    }

    final url =
        '${serverController.server.appServerAddress}config/irx/app_version/V$appVersion';

    await ApiService.instance.request(
      method: HttpMethod.post,
      url: url,
      //   headers: HttpController().getHeader(),
      data: {'market': appMarket},
      onSuccess: (response) async {
        _config = Config.fromJson(response.data);

        // return null if no config found for the version
        if (_config == null) return;

        // Check if the user just updated the app and save the version
        if (_savedVersion != null &&
            _savedVersion != configController.appVersion!.version &&
            "V${configController.appVersion!.version}" ==
                _config!.latestVersion &&
            compareVersions(
                  configController.appVersion!.version,
                  _savedVersion!,
                ) ==
                1) {
          // If the user just updated, call the justUpdate function
          currentConfigType = ConfigTypes.isJustUpdated;
        } else {
          // Everything is up to date
          if (!_config!.isHaveUpdate) {
            currentConfigType = ConfigTypes.upToDate;
          } else {
            // We have an update here
            if (_config!.isMashe) {
              currentConfigType = ConfigTypes.mashe;
            } else if (_config!.isPreMashe) {
              currentConfigType = ConfigTypes.preMashe;
            } else {
              currentConfigType = ConfigTypes.updateAvailable;
            }
          }
        }

        result.complete(currentConfigType);
      },
      onCatchDioException: (error) {
        if (error.response?.statusCode == 404) {
          // When no config found for the version, return up to date
          currentConfigType = ConfigTypes.upToDate;
        }
        result.complete(currentConfigType);
      },
      onCatchException: (e) => result.complete(currentConfigType),
    );

    configType = currentConfigType;

    return result.future;
  }

  Future<ConfigTypes> fetchAppVersionJustUpdate() async {
    Completer<ConfigTypes> result = Completer<ConfigTypes>();
    ConfigTypes configType = ConfigTypes.upToDate;

    // Get saved version of the application
    await getSavedVersion();

    // Just for Android and iOS applications
    if (kIsWeb) {
      result.complete(ConfigTypes.upToDate);
      return result.future;
    }

    String? appVersion = _savedVersion;
    String? appMarket = configController.appVersion?.market.marketSlug.name;

    if (appVersion == null) {
      result.complete(ConfigTypes.upToDate);
      return result.future;
    }

    final url =
        '${serverController.server.appServerAddress}config/irx/app_version/V$appVersion';

    await ApiService.instance.request(
      method: HttpMethod.post,
      url: url,
      // headers: HttpController().getHeader(),
      data: {'market': appMarket},
      onSuccess: (response) async {
        _config = Config.fromJson(response.data);
        if (_config == null) return;

        // Fill notes when just update mode is on
        _justUpdatedReleaseNotes = _config!.releaseNotes;
        configType = ConfigTypes.isJustUpdated;

        result.complete(configType);
      },
      onCatchDioException: (_) => result.complete(configType),
      onCatchException: (e) => result.complete(configType),
    );

    await setVersion();

    return result.future;
  }

  Future<void> setVersion({String? version}) async {
    if (configController.appVersion == null) return;

    _savedVersion = version ?? configController.appVersion!.version;

    final configData = json.encode({'app_version': _savedVersion});

    final pref = await SharedPreferences.getInstance();
    pref.setString(AllStoragesKey.configData, configData);
  }

  Future<void> getSavedVersion() async {
    final pref = await SharedPreferences.getInstance();

    if (pref.containsKey(AllStoragesKey.configData)) {
      final extractedConfigData = json.decode(
        pref.getString(AllStoragesKey.configData)!,
      );

      _savedVersion = extractedConfigData['app_version'];

      //if downgraded the version somehow
      if (compareVersions(
            configController.appVersion!.version,
            _savedVersion!,
          ) ==
          -1) {
        //save the older version to pref and savedVersion
        await setVersion(version: configController.appVersion!.version);
      }
    } else {
      await setVersion();
    }
  }

  int compareVersions(String currentVersion, String savedVersion) {
    // Split the version string into components
    List<int> currentVersionList = currentVersion
        .split('.')
        .map(int.parse)
        .toList();
    List<int> savedVersionList = savedVersion
        .split('.')
        .map(int.parse)
        .toList();

    // Compare each component (major, minor, patch) in sequence
    for (int i = 0; i < currentVersionList.length; i++) {
      if (currentVersionList[i] > savedVersionList[i]) {
        return 1; // version1 is greater
      } else if (currentVersionList[i] < savedVersionList[i]) {
        return -1; // version2 is greater
      }
    }

    return 0; // versions are equal
  }

  Future getConfigModal(BuildContext context) async {
    if (!_modalShownThisSession) {
      //show pre-mashe or update available modal
      //at the main screen if got successfully from server
      showPreMasheUpdateModal(context);

      //show release note after update
      showReleaseNoteModal(context);

      _modalShownThisSession = true;
    }
  }

  Future<void> showPreMasheUpdateModal(BuildContext context) async {
    if (configType == ConfigTypes.preMashe ||
        configType == ConfigTypes.updateAvailable) {
      const CustomModalBottomSheet(
        bottomSheetModal: ModalShowConfig(),
      ).openBottomSheet(context: context);
    }
  }

  Future<void> showReleaseNoteModal(BuildContext context) async {
    if (configType == ConfigTypes.isJustUpdated &&
        _justUpdatedReleaseNotes.isNotEmpty) {
      CustomModalBottomSheet(
        bottomSheetModal: AfterUpdateModal(
          releaseNotes: _justUpdatedReleaseNotes,
        ),
        actionOnCloseModal: (_) async => await fetchAppVersion(),
      ).openBottomSheet(context: context);
    }
  }
}
