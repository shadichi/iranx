// Project imports:
import '/../res/common/universal_converter.dart';

class FaqType {
  final num id;
  final String documentId;
  final String slug;
  final String createdAt;
  final String updatedAt;
  final String publishedAt;

  FaqType({
    required this.id,
    required this.documentId,
    required this.slug,
    required this.createdAt,
    required this.updatedAt,
    required this.publishedAt,
  });

  factory FaqType.fromJson(dynamic json) {
    return FaqType(
      id: DynamicConverter.toNumValue(json['id']),
      documentId: DynamicConverter.toStringValue(json['documentId']),
      slug: DynamicConverter.toStringValue(json['slug']),
      createdAt: DynamicConverter.toStringValue(json['createdAt']),
      updatedAt: DynamicConverter.toStringValue(json['updatedAt']),
      publishedAt: DynamicConverter.toStringValue(json['publishedAt']),
    );
  }

  FaqType copyWith({
    num? id,
    String? documentId,
    String? slug,
    String? createdAt,
    String? updatedAt,
    String? publishedAt,
  }) {
    return FaqType(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      slug: slug ?? this.slug,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      publishedAt: publishedAt ?? this.publishedAt,
    );
  }
}
