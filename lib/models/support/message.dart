// Project imports:
import '../../res/enum/support/message_score.dart';
import '../../res/enum/support/sender_type.dart';
import 'media.dart';
import 'operator.dart';

class Message {
  final String? id;
  final DateTime createdAt;
  final String content;
  final SenderType senderType;
  final String rate;
  final Operator operator;
  final List<Media> medias;
  final MessageScore score;

  Message({
    required this.id,
    required this.createdAt,
    required this.content,
    required this.senderType,
    required this.rate,
    required this.operator,
    required this.medias,
    required this.score,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      createdAt: DateTime.parse(json['created_at']),
      content: json['content'],
      senderType: json['send_type'] == 'user-to-operator'
          ? SenderType.user
          : SenderType.operator,
      rate: json['score'] ?? '',
      operator: Operator.fromJson(json['operator'] ?? {}),
      medias: json['medias'] != null
          ? (json['medias'] as List).map((e) => Media.fromJson(e)).toList()
          : [],
      score: stringToMessageScore(json['score']),
    );
  }
}
