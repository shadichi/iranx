// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../res/common/faq_icon_helper.dart';
import '/../res/common/universal_converter.dart';

class FaqCategory {
  final String documentId;
  final String slug;
  final String title;
  final IconData icon;

  FaqCategory({
    required this.documentId,
    required this.slug,
    required this.title,
    required this.icon,
  });

  factory FaqCategory.fromJson(Map<String, dynamic> json) {
    return FaqCategory(
      documentId: DynamicConverter.toStringValue(json['documentId']),
      slug: DynamicConverter.toStringValue(json['slug']),
      title: DynamicConverter.toStringValue(json['title']),
      icon: FaqIconHelper.getIcon(
        DynamicConverter.toNullableStringValue(json['icon']?['name']),
      ),
    );
  }

  FaqCategory copyWith({
    String? documentId,
    String? slug,
    String? title,
    IconData? icon,
  }) {
    return FaqCategory(
      documentId: documentId ?? this.documentId,
      slug: slug ?? this.slug,
      title: title ?? this.title,
      icon: icon ?? this.icon,
    );
  }
}
