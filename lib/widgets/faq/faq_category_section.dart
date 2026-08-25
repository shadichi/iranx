// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../controllers/profile/faq_controller.dart';
import '/../controllers/utils/size_controller.dart';

class FaqCategorySection extends StatefulWidget {
  final GestureTapCallback? onTap;
  final FaqController faqController;

  const FaqCategorySection({
    super.key,
    required this.onTap,
    required this.faqController,
  });

  @override
  State<FaqCategorySection> createState() => _FaqCategorySectionState();
}

class _FaqCategorySectionState extends State<FaqCategorySection> {
  @override
  void initState() {
    super.initState();

    widget.faqController.setSelectedCategoryIndex = -1;
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);
    final double categoryWidth = width / 2 - 26;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'category_of_questions'.tr,
          textAlign: TextAlign.start,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          runAlignment: WrapAlignment.center,
          children: List.generate(
            widget.faqController.faqCategories.length,
            (int index) => Obx(() {
              bool isSelected =
                  widget.faqController.selectedCategoryIndex.value == index;

              return FilterChip(
                showCheckmark: false,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                padding: EdgeInsets.zero,
                labelPadding: EdgeInsets.zero,
                label: SizedBox(
                  width: categoryWidth,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 16),
                      Icon(
                        size: 24,
                        color: theme.colorScheme.primary,
                        widget.faqController.faqCategories[index].icon,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.faqController.faqCategories[index].title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: isSelected
                              ? FontWeight.w500
                              : FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
                side: BorderSide(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.primaryContainer,
                ),
                selected: isSelected,
                onSelected: (bool selected) async {
                  widget.faqController.setSelectedCategoryIndex = selected
                      ? index
                      : -1;

                  //if onTap is not null then call it
                  if (widget.onTap != null) {
                    widget.onTap!();
                  }
                },
              );
            }),
          ).toList(),
        ),
      ],
    );
  }
}
