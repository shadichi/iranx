// Flutter imports:
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import 'I10n/app_translations.dart';
import 'controllers/authorization/authorization_module_initializer.dart';
import 'controllers/binding_controller.dart';
import 'controllers/routes/custom_back_button_dispatcher.dart';
import 'controllers/theme_controller.dart';
import 'controllers/utils/scroll_controller.dart' as scroll;
import 'controllers/utils/size_controller.dart';
import 'debug_overlay_host.dart';
import 'res/common/media_query_wrapper.dart';
import 'res/env/irx_env_helper.dart';
import 'res/key/all_controllers_key.dart';

class StartIranExchangeApp extends StatefulWidget {
  const StartIranExchangeApp({super.key});

  @override
  State<StartIranExchangeApp> createState() => _StartIranExchangeApp();
}

class _StartIranExchangeApp extends State<StartIranExchangeApp> {
  late BindingController bindingController;

  @override
  void initState() {
    // init env helper for further usage
    IrxEnvHelper.init();

    // init bindings
    setUpDi();

    super.initState();
  }

  void setUpDi() {
    //set up dependency injection for authorization_module
    AuthorizationModuleInitializer.initBinding();

    // init binding controller for iran_exchange
    bindingController = BindingController();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: View.of(context).display.size.width,
      child: Center(
        child: SizedBox(
          width: SizeController().getWidthOfScreen(context),
          child: GestureDetector(
            //it's for unfocus textfield when tap on screen
            behavior: HitTestBehavior.opaque,
            onTap: () {
              FocusScopeNode currentFocus = FocusScope.of(context);
              if (!currentFocus.hasPrimaryFocus &&
                  currentFocus.focusedChild != null) {
                FocusManager.instance.primaryFocus?.unfocus();
              }
            },
            child: Directionality(
              textDirection: .ltr,
              child: Stack(
                children: [
                  GetBuilder<ThemeController>(
                    init: ThemeController(),
                    tag: AllControllersKey.themeControllerKey,
                    builder: (themeController) {
                      return MediaQueryWrapper(
                        child: Obx(() {
                          return GetMaterialApp.router(
                            title: 'IranExchange',
                            scrollBehavior: scroll.ScrollController(),
                            theme: themeController.getLightThemeData(),
                            darkTheme: themeController.getDarkThemeData(),
                            themeMode: themeController.currentTheme,
                            translations: AppTranslations(),
                            locale: const Locale('fa'),
                            fallbackLocale: const Locale('fa'),
                            routeInformationParser:
                                bindingController
                                    .routeController
                                    .isStartApp
                                    .value
                                ? bindingController
                                      .routeController
                                      .startRouteConfig
                                      ?.routeInformationParser
                                : bindingController
                                      .routeController
                                      .routeConfig
                                      ?.routeInformationParser,
                            routerDelegate:
                                bindingController
                                    .routeController
                                    .isStartApp
                                    .value
                                ? bindingController
                                      .routeController
                                      .startRouteConfig
                                      ?.routerDelegate
                                : bindingController
                                      .routeController
                                      .routeConfig
                                      ?.routerDelegate,
                            routeInformationProvider:
                                bindingController
                                    .routeController
                                    .isStartApp
                                    .value
                                ? bindingController
                                      .routeController
                                      .startRouteConfig
                                      ?.routeInformationProvider
                                : bindingController
                                      .routeController
                                      .routeConfig
                                      ?.routeInformationProvider,
                            backButtonDispatcher: CustomBackButtonDispatcher(),
                          );
                        }),
                      );
                    },
                  ),
                  Obx(
                    () =>
                        bindingController
                                .accessController
                                .isDebugFeaturesAccessible
                                .value ||
                            !kReleaseMode
                        ? const DebugOverlayHost()
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
