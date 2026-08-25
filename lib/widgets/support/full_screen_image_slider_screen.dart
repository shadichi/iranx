// Dart imports:
import 'dart:ui';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';

// Project imports:
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/utils/download_manager_controller.dart';
import '../../controllers/utils/size_controller.dart';
import '../../global_configs.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../common/custom_cached_network_image.dart';
import '../common/custom_scaffold.dart';
import '../common/snack_bars.dart';
import '../common/stages_bar.dart';
import '/widgets/common/spin_kit_three_bounce.dart';

class FullScreenImageSliderScreen extends StatefulWidget {
  final List<(String, bool)> imageUrls;
  final int currentActiveIndex;
  final String? orderDisplayID;
  final String? ticketDisplayID;
  final bool isQrCode;

  const FullScreenImageSliderScreen({
    super.key,
    required this.imageUrls,
    required this.currentActiveIndex,
    this.orderDisplayID,
    this.ticketDisplayID,
    this.isQrCode = false,
  });

  @override
  State<FullScreenImageSliderScreen> createState() =>
      _FullScreenImageSliderScreenState();
}

class _FullScreenImageSliderScreenState
    extends State<FullScreenImageSliderScreen> {
  final globalKey = GlobalKey();
  late int currentIndex;
  bool isDownloadProcessing = false;
  PageController pageController = PageController();

  @override
  void initState() {
    super.initState();
    // Set the initial page to the desired index
    currentIndex = widget.currentActiveIndex;
    pageController = PageController(initialPage: currentIndex);
  }

  Future<bool> shareQrImage() async {
    try {
      RenderRepaintBoundary boundary =
          globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      //captures qr image
      var image = await boundary.toImage();
      ByteData? byteData = await image.toByteData(format: ImageByteFormat.png);
      Uint8List pngBytes = byteData!.buffer.asUint8List();
      if (!context.mounted) {
        return false;
      }

      return await DownloadManagerController().shareFile(
        pngBytes,
        'qrCode${DateTime.now().millisecondsSinceEpoch}.png',
        'image/png',
        // ignore: use_build_context_synchronously
        context,
      );
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return CustomScaffold(
      appBarBackButtonTap: () => AppNavigator.pop(),
      appBarBackButton: const Icon(Icons.close),
      appBarActions: [
        isDownloadProcessing
            ? Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: SpinKitThreeBounce(
                      size: 14.0,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 24),
                ],
              )
            : Row(
                children: [
                  InkWell(
                    borderRadius: globalBorderRadius * 10,
                    onTap: () async {
                      setState(() {
                        isDownloadProcessing = true;
                      });
                      String url = widget.imageUrls[currentIndex].$1;
                      String imageID = url.split('/').last;
                      String fileName = '$imageID.png';
                      if (widget.orderDisplayID != null) {
                        fileName =
                            "order-${widget.orderDisplayID}-${currentIndex + 1}.png";
                      }
                      bool result = false;
                      if (widget.imageUrls[currentIndex].$2) {
                        result = await shareQrImage();
                      } else {
                        result = await DownloadManagerController()
                            .downloadAndShare(
                              url,
                              fileName,
                              'image/png',
                              context,
                            );
                      }
                      if (result) {
                        showSnackBar(
                          title: 'success'.tr,
                          message: 'downloaded_successfully'.tr,
                          type: SnackBarType.success,
                        );
                      } else {
                        showSnackBar(
                          title: 'error'.tr,
                          message: 'download_failed'.tr,
                          type: SnackBarType.fail,
                        );
                      }

                      setState(() {
                        isDownloadProcessing = false;
                      });
                    },
                    child: Padding(
                      padding: globalMarginAll * 2,
                      child: const Icon(Icons.download_sharp, size: 24),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
      ],
      bodyBuilder: (BuildContext context) {
        return GestureDetector(
          onVerticalDragEnd: (_) {
            AppNavigator.pop();
          },
          child: Column(
            children: [
              Expanded(
                flex: 10,
                child: PageView.builder(
                  itemCount: widget.imageUrls.length,
                  controller: pageController,
                  onPageChanged: (index) {
                    setState(() {
                      currentIndex = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return InteractiveImage(
                      globalKey: globalKey,
                      imageUrl: widget.imageUrls[index].$1,
                      isQrCode: widget.imageUrls[index].$2,
                    );
                  },
                ),
              ),
              Visibility(
                visible: widget.imageUrls.length > 1,
                child: Expanded(
                  flex: 1,
                  child: StagesBar(
                    totalSteps: widget.imageUrls.length,
                    currentStep: currentIndex,
                    isSlider: true,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class InteractiveImage extends StatefulWidget {
  final String imageUrl;
  final bool isQrCode;
  final GlobalKey globalKey;

  const InteractiveImage({
    super.key,
    required this.imageUrl,
    this.isQrCode = false,
    required this.globalKey,
  });

  @override
  State<InteractiveImage> createState() => _InteractiveImageState();
}

class _InteractiveImageState extends State<InteractiveImage> {
  double scale = 1.0;

  @override
  Widget build(BuildContext context) {
    var height = SizeController().getHeightOfScreen(context);
    var width = SizeController().getWidthOfScreen(context);
    var theme = Theme.of(context);

    return GestureDetector(
      onDoubleTap: () {
        setState(() {
          scale = scale == 1.0 ? 2.0 : 1.0;
        });
      },
      child: Transform.scale(
        scale: scale,
        child: SizedBox(
          width: width,
          height: height,
          child: Center(
            child: Hero(
              tag: 'imageHero',
              child: widget.isQrCode
                  ? RepaintBoundary(
                      key: widget.globalKey,
                      child: QrImageView(
                        data: widget.imageUrl,
                        dataModuleStyle: QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: theme.colorScheme.onSurface,
                        ),
                        eyeStyle: QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    )
                  : CustomCachedNetworkImage(imageUrl: widget.imageUrl),
            ),
          ),
        ),
      ),
    );
  }
}
