// Project imports:
import '/../res/common/universal_converter.dart';
import 'faq_category.dart';
import 'faq_question.dart';
import 'faq_type.dart';

class Faq {
  final String documentId;
  final List<FaqQuestion> question;
  final String coinName;
  final FaqCategory? faqCategory;
  final FaqType? faqType;

  Faq({
    required this.documentId,
    required this.question,
    required this.coinName,
    this.faqCategory,
    this.faqType,
  });

  factory Faq.fromJson(Map<String, dynamic> json) {
    return Faq(
      documentId: DynamicConverter.toStringValue(json['documentId']),
      coinName: DynamicConverter.toStringValue(json['coinName']),
      question: json['question'] != null
          ? (json['question'] as List)
                .map((item) => FaqQuestion.fromJson(item))
                .toList()
          : [],
      faqCategory: json['faqCategory'] != null
          ? FaqCategory.fromJson(json['faqCategory'])
          : null,
      faqType: json['faqType'] != null
          ? FaqType.fromJson(json['faqType'])
          : null,
    );
  }

  Faq copyWith({
    String? documentId,
    List<FaqQuestion>? question,
    String? coinName,
    FaqCategory? faqCategory,
    FaqType? faqType,
  }) {
    return Faq(
      documentId: documentId ?? this.documentId,
      question:
          question ??
          this.question.map((faqQuestion) => faqQuestion.copyWith()).toList(),
      coinName: coinName ?? this.coinName,
      faqCategory: faqCategory ?? this.faqCategory?.copyWith(),
      faqType: faqType ?? this.faqType?.copyWith(),
    );
  }
}
