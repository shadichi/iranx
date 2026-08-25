// Flutter imports:

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cached_network_image_platform_interface/cached_network_image_platform_interface.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/authentication/auth_controller.dart';
import '../../controllers/http/http_controller.dart';
import '../../res/assets.dart';
import '../../res/key/all_controllers_key.dart';

class CustomCachedNetworkImage extends StatelessWidget {
  CustomCachedNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.needAuth = true,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final bool needAuth;
  final BoxFit fit;
  final Widget Function(BuildContext, String)? placeholder;
  final AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );
  final Widget Function(BuildContext, String, dynamic)? errorWidget;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      httpHeaders: HttpController().getHeader(needAuth: needAuth),
      imageUrl: imageUrl,
      fit: fit,
      width: width,
      height: height,
      placeholder: placeholder,
      imageRenderMethodForWeb: ImageRenderMethodForWeb.HttpGet,
      errorWidget:
          errorWidget ??
          (context, url, error) {
            return Image.asset(
              Get.find<AssetsController>(
                tag: AllControllersKey.assetsControllerKey,
              ).getAsset(Assets.of(context).images.default_png),
            );
          },
    );
  }
}
