// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';

// Project imports:
import '../../models/strapi/faq/faq.dart';
import '../../models/strapi/faq/faq_category.dart';
import '../../models/strapi/faq/faq_question.dart';
import '../server_controller.dart';
import '/../controllers/http/http_controller.dart';
import '/../global_configs.dart';
import '/../models/strapi/strapi_request_input.dart';
import '/../res/key/all_controllers_key.dart';

class FaqController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  // Track the expanded state of each tile
  List<bool> isExpandedList = [];

  String _apiMessage = nullString;

  final RxInt _selectedCategoryIndex = (-1).obs;

  List<Faq> _faqs = [];

  final List<FaqCategory> _faqCategories = [];

  //all getter
  List<Faq> get faqs => _faqs;

  String get apiMessage => _apiMessage;

  List<FaqCategory> get faqCategories => _faqCategories;

  RxInt get selectedCategoryIndex => _selectedCategoryIndex;

  //all setter
  set setSelectedCategoryIndex(int index) =>
      _selectedCategoryIndex.value = index;

  //fill the expanded list with false value
  void fillExpandedList(List<FaqQuestion> filteredFaqList) {
    isExpandedList.clear();

    //set expanded state for each faq as false
    isExpandedList = List.generate(filteredFaqList.length, (index) => false);
  }

  void resetExpandedList() => isExpandedList = [];

  Future<bool> getFaqs({required final StrapiRequestInput inputs}) async {
    bool result = false;

    // Construct the query string dynamically
    String queryString = '';

    // Add filters
    if (inputs.filters.isNotEmpty) {
      queryString += inputs.filters.entries
          .map((entry) => 'filters${entry.key.toQueryString(entry.value)}')
          .join('&');
    }

    queryString += queryString.isEmpty ? '' : '&';

    // Add populate options
    if (inputs.customPopulate?.isNotEmpty ?? false) {
      queryString += inputs.customPopulate!.entries
          .map((entry) => 'populate${entry.key.toPopulateString(entry.value)}')
          .join('&');
    }
    queryString += queryString.isEmpty ? '' : '&';

    if (inputs.populate != null) {
      queryString += 'populate=${inputs.populate}';
    }

    await ApiService.instance.request(
      method: HttpMethod.get,
      url: '${serverController.server.strapiServerAddress}faqs?$queryString',
      headers: HttpController().getHeader(needAuth: false),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        _faqs.clear();

        _faqs = (response.data['data'] as List)
            .map((category) => Faq.fromJson(category))
            .toList();

        _faqCategories.clear();
        for (Faq faq in _faqs) {
          if (faq.faqCategory != null) {
            _faqCategories.add(faq.faqCategory!);
          }
        }

        final distinctCategories = {
          for (final category in _faqCategories) category.documentId: category,
        }.values.toList();

        // fill _faqCategories with distinct categories
        _faqCategories
          ..clear()
          ..addAll(distinctCategories);

        result = true;
      },
    );
    return result;
  }
}
