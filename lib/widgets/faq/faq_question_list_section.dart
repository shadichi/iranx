// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/profile/faq_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../global_configs.dart';
import '../../models/route/routes_name.dart';
import '../../models/strapi/faq/faq_question.dart';
import '../../res/iconsax.dart';
import '../shimmer/faq_list_shimmer.dart';
import '/../models/strapi/strapi_request_input.dart';

class FaqQuestionListSection extends StatefulWidget {
  final FaqController? faqController;
  final Widget? title;
  final EdgeInsets padding;
  final bool needToShowMore;
  final bool needBackground;
  final StrapiRequestInput inputs;
  final double topPadding;
  final double bottomPadding;

  const FaqQuestionListSection({
    super.key,
    this.title,
    required this.inputs,
    this.faqController,
    this.needBackground = false,
    this.needToShowMore = false,
    this.padding = EdgeInsets.zero,
    this.topPadding = 100,
    this.bottomPadding = 200,
  });

  @override
  State<FaqQuestionListSection> createState() => _FaqQuestionListSectionState();
}

class _FaqQuestionListSectionState extends State<FaqQuestionListSection> {
  late FaqController faqController;

  int maxFilterLength = 5;
  int lengthFilterList = 0;

  bool isFaqLoading = true;

  List<FaqQuestion>? _filteredFaqList;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      //fill or init faq controller
      faqController = widget.faqController ?? FaqController();

      await _fetchFaqQuestions();
    });
    super.initState();
  }

  Future<void> _fetchFaqQuestions() async {
    setState(() => isFaqLoading = true);

    bool isSuccess = await faqController.getFaqs(inputs: widget.inputs);

    _filteredFaqList = null;

    if (isSuccess && faqController.faqs.isNotEmpty) {
      _filteredFaqList = [];
      //fill filteredFaqList with faqController.faqs
      for (var faq in faqController.faqs) {
        for (var question in faq.question) {
          _filteredFaqList?.add(question);
        }
      }
    }

    //calculate count FAQ base on `needToShowMore`
    _calculateLength();
    setState(() => isFaqLoading = false);
  }

  //calculate length of faq base on screen
  void _calculateLength() {
    if (_filteredFaqList == null || _filteredFaqList!.isEmpty) return;

    setState(() {
      lengthFilterList =
          _filteredFaqList!.length > maxFilterLength && widget.needToShowMore
          ? maxFilterLength
          : _filteredFaqList!.length;

      //first clear all expand status
      faqController.fillExpandedList(_filteredFaqList ?? []);
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    return Column(
      children: [
        if (isFaqLoading) ...[
          const SizedBox(height: 16),
          const FaqListShimmer(itemCount: 2),
        ] else if (_filteredFaqList == null ||
            (_filteredFaqList?.isEmpty ?? false)) ...[
          const SizedBox.shrink(),
        ] else ...[
          Column(
            children: [
              const SizedBox(height: 48),
              Container(
                padding: widget.padding,
                color: widget.needBackground
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.title != null) ...[
                      widget.title!,
                      const SizedBox(height: 8),
                    ],
                    ListView.separated(
                      shrinkWrap: true,
                      itemCount: _filteredFaqList!.length,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (BuildContext context, int index) {
                        return ExpansionTile(
                          onExpansionChanged: (isExpanded) async {
                            setState(() {
                              faqController.isExpandedList[index] = isExpanded;
                            });
                          },
                          trailing: Icon(
                            faqController.isExpandedList[index]
                                ? Iconsax.arrow_up_2_linear
                                : Iconsax.arrow_down_1_linear,
                            color: faqController.isExpandedList[index]
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outlineVariant,
                          ),
                          childrenPadding: EdgeInsets.zero,
                          tilePadding: EdgeInsets.zero,
                          title: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                children: [
                                  const SizedBox(height: 2),
                                  Icon(
                                    size: 24,
                                    Iconsax.message_question_linear,
                                    color: faqController.isExpandedList[index]
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.inversePrimary,
                                  ),
                                ],
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  _filteredFaqList?[index].question ?? '-',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w400,
                                    color: faqController.isExpandedList[index]
                                        ? theme.colorScheme.onSurface
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          children: [
                            if (faqController.isExpandedList[index])
                              Row(
                                children: [
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Padding(
                                      padding: globalMargin * 4,
                                      child: Text(
                                        textAlign: TextAlign.start,
                                        _filteredFaqList?[index].answer ?? '-',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w400,
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        );
                      },
                      separatorBuilder: (context, index) {
                        return Divider(
                          height: 1,
                          color: theme.colorScheme.primaryContainer,
                        );
                      },
                    ),
                    if (widget.needToShowMore &&
                        (_filteredFaqList?.length ?? 0) > 5) ...[
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () {
                          //close modal first then navigate to faq screen
                          AppNavigator.pop();

                          AppNavigator.goNamed(
                            routeName: RoutesName.faqScreen,
                            extra: {'source': AppNavigator.getCurrentUrl()},
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Iconsax.arrow_down_1_linear,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              'more'.tr,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
