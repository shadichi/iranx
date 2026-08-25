// Flutter imports:
import 'package:flutter/material.dart';

class CustomTranslationParser extends StatelessWidget {
  final String message;
  final TextStyle? boldStyle;
  final TextStyle? textStyle;

  //this widget is used for parsing bold tags in the translation
  //it is used in the app_translations.dart file
  //other tags can be add to this widget

  const CustomTranslationParser({
    super.key,
    required this.message,
    this.boldStyle,
    this.textStyle,
  });

  List<TextSpan> _parseBoldTags(String text, BuildContext context) {
    final regex = RegExp(r'<b>(.*?)<\/b>'); // find <b>...</b> parts
    final spans = <TextSpan>[];
    int lastIndex = 0;

    for (final match in regex.allMatches(text)) {
      // Add normal text before the <b> tag
      if (match.start > lastIndex) {
        spans.add(TextSpan(text: text.substring(lastIndex, match.start)));
      }

      // Add bold text inside the <b> tag
      final boldText = match.group(1);
      spans.add(
        TextSpan(
          text: boldText,
          style:
              boldStyle ??
              Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      );

      lastIndex = match.end;
    }

    // Add remaining text after the last </b>
    if (lastIndex < text.length) {
      spans.add(TextSpan(text: text.substring(lastIndex)));
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: textStyle ?? Theme.of(context).textTheme.bodyMedium,
        children: _parseBoldTags(message, context),
      ),
    );
  }
}
