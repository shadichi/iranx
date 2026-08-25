// Project imports:
import '../../res/common/universal_converter.dart';

class TermItem {
  final num id;
  final String title;
  final String term;

  TermItem({required this.id, required this.title, required this.term});

  factory TermItem.fromJson(Map<String, dynamic> json) => TermItem(
    id: DynamicConverter.toNumValue(json['id']),
    title: DynamicConverter.toStringValue(json['title']),
    term: DynamicConverter.toStringValue(json['term']),
  );
}
