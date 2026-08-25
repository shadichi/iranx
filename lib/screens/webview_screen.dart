// Dart imports:
import 'dart:developer';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

// Project imports:
import '../../res/iconsax.dart';
import '../controllers/handle_destination/url_destination_controller.dart';
import '../controllers/routes/app_navigator.dart';
import '../global_configs.dart';
import '../models/route/deep_link_redirect_helper.dart';
import '../models/route/redirect_event.dart';
import '../res/enum/incoming_link_type.dart';
import '/../controllers/profile/wallet/wallet_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../res/common/color_scheme.dart';
import '/../res/enum/purchases_source.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/custom_scaffold.dart';

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({
    super.key,
    this.title,
    this.paymentMode = false,
    this.purchaseSources,
    this.isGoftino = false,
    required this.initialUrl,
  });

  final String? title;
  final bool isGoftino;
  final bool paymentMode;
  final PurchaseSources? purchaseSources;
  final String initialUrl;

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  var loadingPercentage = 0;
  bool cancelButtonIsDisable = false;
  final WebViewController controller = WebViewController();

  UrlDestinationController paymentDestinationController = Get.find(
    tag: AllControllersKey.urlDestinationControllerKey,
  );

  String gatewayName = "";

  String currentUrl = "";

  @override
  void initState() {
    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..enableZoom(true)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            log('started: $url');
            getCurrentUrl();
            //when payment mode is on callBack and refer-to-gateway, disable cancel button
            if (url.contains('callback') || url.contains('refer-to-gateway')) {
              log('disable cancel button');
              setState(() {
                cancelButtonIsDisable = true;
              });
            }
            setState(() {
              loadingPercentage = 0;
            });
          },
          onProgress: (progress) {
            log(progress.toString());
            setState(() {
              loadingPercentage = progress;
            });
          },
          onPageFinished: (url) {
            log("onPageFinished on Web View Screen -> $url");
            if (url.contains('success') || url.contains('error')) {
              final uri = Uri.parse(url);

              final DeepLinkRedirectHelper? deepLink;

              if (uri.path.toLowerCase().contains('/response-bank-app/')) {
                deepLink = DeepLinkRedirectHelper.fromParamsUri(uri);
              } else if (uri.path.toLowerCase().contains('appredirect')) {
                deepLink = DeepLinkRedirectHelper.fromUri(uri);
              } else {
                //unknown deepLink type
                deepLink = null;
                customLogger.error(
                  'IRANEXCHANGE UNIVERSAL REDIRECTION -> unknown deepLink type from webview',
                );
              }

              RedirectEvent redirectEvent = RedirectEvent(
                type: IncomingLinkType.deepLink.name,
                uri: Uri.parse(url),
                deepLinkHelper: deepLink,
              );

              paymentDestinationController.handleDestination(redirectEvent);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.initialUrl));

    //TODO : here must handle the gateway name
    switch (widget.purchaseSources) {
      case PurchaseSources.walletCharge:
        {
          WalletController walletController = Get.find(
            tag: AllControllersKey.walletControllerKey,
          );
          //fill value for gateway name
          gatewayName =
              walletController.gatewayController?.selectedGatewayIndex.value
                  .takeIf((index) => index != -1)
                  ?.let(
                    (index) => walletController
                        .gatewayController!
                        .gateways[index]
                        .name,
                  ) ??
              '';
        }
      default:
        gatewayName = '';
    }
    super.initState();
  }

  Future<void> getCurrentUrl() async {
    String currentUrl = await controller.currentUrl() ?? widget.initialUrl;
    setState(() {
      this.currentUrl = currentUrl;
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return PopScope(
      onPopInvokedWithResult: (bool didPop, var result) {
        if (didPop) {
          return;
        }

        AppNavigator.pop();
      },
      child: CustomScaffold(
        appBar: widget.isGoftino
            ? AppBar(toolbarHeight: 0)
            : AppBar(
                elevation: 0,
                leading: IconButton(
                  onPressed: () {
                    AppNavigator.pop();
                  },
                  icon: const Icon(Icons.close, size: 26),
                ),
                title: Text(
                  widget.title ?? '',
                  style: theme.textTheme.titleMedium,
                ),
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.08,
                ),
                systemOverlayStyle: SystemUiOverlayStyle(
                  statusBarBrightness: Theme.of(context).brightness,
                ),
                actions: [
                  if (widget.paymentMode)
                    SizedBox(
                      width: width,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(width: 5),
                          if (!cancelButtonIsDisable)
                            SizedBox(
                              width: 50,
                              child: IconButton(
                                onPressed: () {
                                  AppNavigator.pop();
                                },
                                icon: const Icon(Icons.close_rounded, size: 26),
                              ),
                            )
                          else
                            Container(width: 50),
                          const SizedBox(width: 5),
                          Expanded(
                            flex: 3,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'purchase_gateway'.trParams({
                                    'gatewayName': gatewayName,
                                  }),
                                  style: theme.textTheme.labelLarge,
                                ),
                                //const SizedBox(height: 4),
                                Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.lock_rounded,
                                        size: 15,
                                        color: Colors.green,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          currentUrl,
                                          maxLines: 1,
                                          overflow: TextOverflow.fade,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                      ),
                    ),
                ],
              ),
        bodyBuilder: (context) => Stack(
          children: [
            WebViewWidget(controller: controller),
            if (loadingPercentage < 100)
              LinearProgressIndicator(
                value: loadingPercentage / 100.0,
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.3,
                ),
                color: theme.colorScheme.primary,
              ),
            //close goftino web view
            if (widget.isGoftino)
              SizedBox(
                height: 80,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      onPressed: () {
                        //close goftino chat and back to select support screen
                        AppNavigator.pop();
                      },
                      icon: Icon(
                        Iconsax.close_circle_linear,
                        size: 28,
                        color: loadingPercentage == 100
                            ? lightColorScheme.surface
                            : lightColorScheme.onSecondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
