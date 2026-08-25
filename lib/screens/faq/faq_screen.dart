// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../models/strapi/faq/faq.dart';
import '../../models/strapi/faq/faq_question.dart';
import '../../res/enum/custom_snackbar_position.dart';
import '../../res/enum/strapi_filter_type.dart';
import '../../res/iconsax.dart';
import '../../widgets/common/snack_bars.dart';
import '/../controllers/profile/faq_controller.dart';
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import '/../models/route/routes_name.dart';
import '/../models/strapi/strapi_request_input.dart';
import '/../res/assets.dart';
import '/../res/key/all_controllers_key.dart';
import '/../widgets/common/bottom_appbar_section.dart';
import '/../widgets/common/custom_back_button.dart';
import '/../widgets/common/custom_error_widget.dart';
import '/../widgets/common/custom_no_item_section.dart';
import '/../widgets/common/custom_scaffold.dart';
import '/../widgets/faq/faq_category_section.dart';
import '/../widgets/shimmer/faq_shimmer.dart';
import '/../widgets/textfield/search_input_custom_text_field.dart';

class FAQScreen extends StatefulWidget {
  final String? source;

  const FAQScreen({super.key, this.source});

  @override
  State<FAQScreen> createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  FaqController faqController = FaqController();

  TextEditingController searchTextEditingController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  bool isFailed = false;
  bool isLoading = true;

  bool isSearchBarOpen = false;

  //use to filter faqs list search and on tap category
  List<FaqQuestion> filteredFaqList = [];
  List<Faq> categoryFaqList = [];

  final animationDurations = const Duration(milliseconds: 300);

  Future<void> _fetchFAQ() async {
    setState(() {
      isLoading = true;
      isFailed = false;
    });

    // Call both functions concurrently and wait for their results
    final results = await faqController.getFaqs(
      inputs: StrapiRequestInput(
        filters: {StrapiFaqFilterType.faqType: StrapiFaqType.support.name},
        // customPopulate: {StrapiFaqFilterType.faqCategory: 'icon'},
        // populate: StrapiFaqFilterType.question.name,
        populate: '*',
      ),
    );

    if (results) {
      categoryFaqList.clear();
      categoryFaqList.addAll(faqController.faqs);

      setFaqList();

      setState(() {
        faqController.fillExpandedList(filteredFaqList);
      });
    } else {
      showSnackBar(
        title: 'error'.tr,
        message: faqController.apiMessage,
        type: SnackBarType.fail,
      );
    }

    setState(() {
      isFailed = !results;
      isLoading = false;
    });
  }

  void setFaqList() {
    filteredFaqList.clear();
    for (Faq faq in categoryFaqList) {
      filteredFaqList.addAll(faq.question);
    }
  }

  // filter list base on given value
  void _filterListQuestions(String value) {
    //search on categories
    categoryFaqList.clear();
    if (value.isNotEmpty) {
      for (Faq item in faqController.faqs) {
        List<FaqQuestion> faqQuestionList = item.question
            .where(
              (faqQuestion) =>
                  faqQuestion.answer.contains(value) ||
                  faqQuestion.question.contains(value),
            )
            .toList();
        if (faqQuestionList.isNotEmpty) {
          categoryFaqList.add(item.copyWith(question: faqQuestionList));
        }
      }
    } else {
      faqController.setSelectedCategoryIndex = -1;
      categoryFaqList.addAll(faqController.faqs);
    }

    //add all FaqQuestions in categoryFaqList to allFaqList
    setFaqList();

    setState(() {
      faqController.fillExpandedList(filteredFaqList);
    });
  }

  //change the visibility of textfield
  void _visibilityTextField() {
    setState(() {
      isSearchBarOpen = !isSearchBarOpen;
    });

    //when search bar is open, focus the text field
    if (isSearchBarOpen) {
      searchFocusNode.requestFocus();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      //reset exiting data
      setState(() {
        faqController.resetExpandedList();
      });

      await _fetchFAQ();
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = SizeController().getWidthOfScreen(context);

    return CustomScaffold(
      isSafeAreaBottom: false,
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (!isSearchBarOpen)
              Expanded(
                child: Text('faq'.tr, style: theme.textTheme.titleMedium),
              ),
            AnimatedCrossFade(
              duration: animationDurations,
              sizeCurve: Curves.easeInOut,
              firstChild: Opacity(
                opacity: isSearchBarOpen
                    ? 0
                    : 1, // Make the icon disappear when the search bar opens
                child: IgnorePointer(
                  ignoring: isSearchBarOpen,
                  // Disable interaction when the search bar is open
                  child: IconButton(
                    onPressed: () {
                      _visibilityTextField();
                      // Remove any category selected before
                      _filterListQuestions('');
                    },
                    icon: Icon(
                      size: 24,
                      Iconsax.search_normal_1_linear,
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ),
              ),
              secondChild: AnimatedContainer(
                duration: animationDurations,
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer.withValues(
                    alpha: 0.4,
                  ),
                  borderRadius: globalBorderRadius * 8,
                ),
                width: isSearchBarOpen ? width * 0.8 : 0,
                child: isSearchBarOpen
                    ? SearchInputCustomTextField(
                        searchTextEditingController:
                            searchTextEditingController,
                        searchFocus: searchFocusNode,
                        search: (searchParam) {
                          _filterListQuestions(searchParam);
                        },
                      )
                    : null,
              ),
              crossFadeState: isSearchBarOpen
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
            ),
            SizedBox(width: isSearchBarOpen ? 24 : 12),
          ],
        ),
        titleSpacing: 0.0,
        automaticallyImplyLeading: false,
        forceMaterialTransparency: true,
        leading: isSearchBarOpen
            ? InkWell(
                borderRadius: globalBorderRadius * 20,
                onTap: () {
                  //clear visibility of text filed
                  _visibilityTextField();

                  //back the filter list to default value
                  _filterListQuestions('');

                  setState(() {
                    searchTextEditingController.text = '';
                  });
                },
                child: Icon(
                  size: 24,
                  Iconsax.close_circle_linear,
                  color: theme.colorScheme.onSurface,
                ),
              )
            : CustomBackButton(
                onTap: () {
                  AppNavigator.go(
                    route: widget.source ?? "/${RoutesName.homeScreen}",
                  );
                },
              ),
        bottom: const BottomAppBarSection(isDivider: true),
      ),
      onRefresh: () async => await _fetchFAQ(),
      isContentFailed: isFailed,
      isContentLoading: isLoading,
      errorBuilder: (BuildContext context) =>
          CustomErrorWidget(onRetry: () async => await _fetchFAQ()),
      loadingBuilder: (BuildContext context) => const FaqShimmer(),
      bodyBuilder: (BuildContext context) => Padding(
        padding: globalMargin * 4,
        child: ListView(
          shrinkWrap: true,
          children: [
            const SizedBox(height: 24),
            AnimatedSwitcher(
              duration: animationDurations,
              transitionBuilder: (child, animation) {
                return SizeTransition(
                  sizeFactor: animation,
                  axis: Axis.vertical,
                  child: child,
                );
              },
              child: !isSearchBarOpen
                  ? FaqCategorySection(
                      faqController: faqController,
                      onTap: () => _filterListQuestions(
                        faqController.selectedCategoryIndex.value != -1
                            ? faqController
                                  .faqCategories[faqController
                                      .selectedCategoryIndex
                                      .value]
                                  .title
                            : '',
                      ),
                    )
                  : null,
            ),
            SizedBox(height: !isSearchBarOpen ? 32 : 0),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => Text(
                    faqController.selectedCategoryIndex.value != -1
                        ? "${'faq'.tr} ${faqController.faqCategories[faqController.selectedCategoryIndex.value].title}"
                        : 'training_and_guidance'.tr,
                    textAlign: TextAlign.start,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (filteredFaqList.isNotEmpty) ...[
                  ListView.separated(
                    shrinkWrap: true,
                    itemCount: filteredFaqList.length,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (BuildContext context, int index) {
                      return ExpansionTile(
                        onExpansionChanged: (isExpanded) async {
                          setState(() {
                            //first clear all expand status
                            faqController.fillExpandedList(filteredFaqList);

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
                                filteredFaqList[index].question,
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
                                      filteredFaqList[index].answer,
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
                ] else ...[
                  CustomNoItemSection(
                    svg: Get.find<AssetsController>(
                      tag: AllControllersKey.assetsControllerKey,
                    ).getAsset(Assets.of(context).images.svgs.not_found_svg),
                    text: 'no_question_found'.tr,
                  ),
                ],
                const SizedBox(height: 100),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
