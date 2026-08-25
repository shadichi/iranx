// Project imports:
import '/../res/common/universal_converter.dart';
import 'term_item.dart';

class TermsAndConditions {
  final num? id;
  final String? description;
  final List<TermItem> termItemList;

  TermsAndConditions({
    required this.id,
    required this.description,
    required this.termItemList,
  });

  factory TermsAndConditions.fromJson(Map<String, dynamic> json) =>
      TermsAndConditions(
        id: DynamicConverter.toNumValue(json['id']),
        description: DynamicConverter.toNullableStringValue(
          json['description'],
        ),
        termItemList: json['terms_inputs'] == null
            ? []
            : List<TermItem>.from(
                json['terms_inputs'].map((x) => TermItem.fromJson(x)),
              ),
      );
}
