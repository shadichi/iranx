// Project imports:
import '/../res/common/universal_converter.dart';

class FaqQuestion {
  final num id;
  final String question;
  final String answer;

  FaqQuestion({required this.id, required this.question, required this.answer});

  factory FaqQuestion.fromJson(Map<String, dynamic> json) {
    return FaqQuestion(
      id: DynamicConverter.toNumValue(json['id']),
      question: DynamicConverter.toStringValue(json['question']),
      answer: DynamicConverter.toStringValue(json['answer']),
    );
  }

  FaqQuestion copyWith({num? id, String? question, String? answer}) {
    return FaqQuestion(
      id: id ?? this.id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
    );
  }
}
