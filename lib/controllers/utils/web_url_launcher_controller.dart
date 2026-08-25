// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

// Project imports:
import '../../models/route/routes_name.dart';
import '../config_controller.dart';
import '../routes/app_navigator.dart';
import '/../res/enum/purchases_source.dart';
import '/../res/key/all_controllers_key.dart';
import '/../screens/webview_screen.dart';

class WebUrlLauncherController {
  final ConfigController configController = Get.find(
    tag: AllControllersKey.configControllerKey,
  );

  //launch url based on market
  void launchWebUrl({
    required String url,
    bool isPaymentMode = false,
    PurchaseSources? purchaseSources,
    VoidCallback? actionOnCloseWebView,
    bool needOpenInTheSameTab = false,
  }) {
    if (configController.appVersion != null) {
      if (configController.appVersion!.market.needsExternalPayment) {
        Uri uri = Uri.parse(url);

        Future<bool> canLaunch = canLaunchUrl(uri);
        canLaunch.then((value) {
          if (value) {
            launchUrl(
              uri,
              mode: LaunchMode.externalApplication,
              webOnlyWindowName: needOpenInTheSameTab
                  ? "_self"
                  : "_blank", // Open payment tab over the current web page - especially for web apps
            );
          } else {
            throw Exception("error while opening payment screen");
          }
        });
      } else {
        navigateToWebViewScreen(
          url: url,
          isGoftino: false,
          paymentMode: isPaymentMode,
          purchaseSources: purchaseSources,
          actionOnCloseWebView: actionOnCloseWebView,
        );
      }
    } else {
      navigateToWebViewScreen(
        url: url,
        isGoftino: false,
        paymentMode: isPaymentMode,
        purchaseSources: purchaseSources,
        actionOnCloseWebView: actionOnCloseWebView,
      );
    }
  }

  //navigate to in app web view
  void navigateToWebViewScreen({
    required String url,
    required bool isGoftino,
    bool paymentMode = false,
    PurchaseSources? purchaseSources,
    VoidCallback? actionOnCloseWebView,
    String? webViewTitle,
  }) {
    AppNavigator.push(
      id: RoutesName.webViewScreen,
      page: WebViewScreen(
        title: webViewTitle,
        initialUrl: url,
        isGoftino: isGoftino,
        paymentMode: paymentMode,
        purchaseSources: purchaseSources,
      ),
    ).then((value) {
      if (actionOnCloseWebView != null) actionOnCloseWebView();
    });
  }

  //open url in web view if not web, otherwise open in browser
  void launchUrlByPlatForm({
    required String url,
    bool isGoftino = false,
    bool paymentMode = false,
    PurchaseSources? purchaseSources,
    bool needOpenInTheSameTab = false,
    bool needLaunchInBrowser = false,
    String? webViewTitle,
  }) {
    if (!kIsWeb && !needLaunchInBrowser) {
      navigateToWebViewScreen(
        url: url,
        webViewTitle: webViewTitle,
        isGoftino: isGoftino,
        paymentMode: paymentMode,
        purchaseSources: purchaseSources,
        actionOnCloseWebView: null,
      );
    } else {
      Uri uri = Uri.parse(url);
      Future<bool> canLaunch = canLaunchUrl(uri);
      canLaunch.then((value) {
        if (value) {
          launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      });
    }
  }
}

//open url in web view if not web, otherwise open in browser
// static void launchUrlByPlatForm({
//   required String url,
//   bool isGoftino = false,
//   bool needOpenInTheSameTab = false,
// }) {
//   if (!kIsWeb) {
//     Get.to(
//       () => WebViewScreen(
//         initialUrl: url,
//         isGoftino: isGoftino,
//       ),
//       transition: Transition.topLevel,
//     );
//   } else {
//     Uri uri = Uri.parse(url);
//     Future<bool> canLaunch = canLaunchUrl(uri);
//     canLaunch.then((value) {
//       if (value) {
//         launchUrl(
//           uri,
//           mode: LaunchMode.externalApplication,
//         );
//       }
//     });
//   }
// }
//}
