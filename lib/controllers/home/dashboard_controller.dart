// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';

// Project imports:
import '../../models/strapi/strapi_request_input.dart';
import '../http/http_controller.dart';
import '../server_controller.dart';
import '/../models/slider/app_image_slider.dart';
import '/../res/key/all_controllers_key.dart';

class DashboardController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  static const double fixedDashBoardSliderHeight = 220;

  // All variable
  String _apiMessage = '';

  final List<AppImageSlider> _sliders = [];

  // All getter
  String get apiMessage => _apiMessage;

  List<AppImageSlider> get sliders => _sliders;

  Future<bool> getDashboardSlider({required StrapiRequestInput inputs}) async {
    bool result = false;
    String queryString = '';

    if (inputs.populate != null) {
      queryString += 'populate=${inputs.populate}';
    }

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(needAuth: false),
      url:
          '${serverController.server.strapiServerAddress}app-image-sliders?$queryString',
      onCatchDioException: (error) {
        _apiMessage = 'error_occurred'.tr;
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = 'error_occurred'.tr;
        result = false;
      },
      onSuccess: (response) {
        _sliders.clear();
        for (var slider in response.data['data']) {
          _sliders.add(AppImageSlider.fromJson(slider));
        }
        result = true;
      },
    );

    return result;
  }
}
