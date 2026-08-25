// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// Package imports:
import 'package:easy_debounce/easy_debounce.dart';
import 'package:get/get.dart';

// Project imports:
import '../../controllers/assets_controller.dart';
import '../../controllers/routes/app_navigator.dart';
import '../../controllers/terms_and_conditions_controller.dart';
import '../../global_configs.dart';
import '../../models/route/routes_name.dart';
import '../../models/terms_and_condition/term_item.dart';
import '../../models/terms_and_condition/terms_and_conditions.dart';
import '../../res/assets.dart';
import '../../res/iconsax.dart';
import '../../res/key/all_controllers_key.dart';
import '../../widgets/common/bottom_appbar_section.dart';
import '../../widgets/common/custom_back_button.dart';
import '../../widgets/common/custom_error_widget.dart';
import '../../widgets/common/custom_no_item_section.dart';
import '../../widgets/common/custom_scaffold.dart';
import '../../widgets/shimmer/term_and_condition_shimmer.dart';
import '../../widgets/term_and_condition/term_and_condition_expand_item.dart';
import '../../widgets/textfield/search_input_custom_text_field.dart';

class TermsAndConditionsScreen extends StatefulWidget {
  final String? source;
  const TermsAndConditionsScreen({super.key, this.source});

  @override
  State<TermsAndConditionsScreen> createState() =>
      _TermsAndConditionsScreenState();
}

class _TermsAndConditionsScreenState extends State<TermsAndConditionsScreen> {
  bool isLoading = true;
  bool isSearchBarOpen = false;

  final TermsAndConditionsController termsAndConditionsController =
      TermsAndConditionsController();

  TermsAndConditions? termsAndConditions;
  List<TermItem> tempTermItems = [];

  final animationDurations = const Duration(milliseconds: 300);

  // Track the expanded state of each tile
  List<bool> _isExpandedList = [];

  TextEditingController searchTextEditingController = TextEditingController();
  final FocusNode termsAndConditionsFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    SchedulerBinding.instance.addPostFrameCallback(
      (_) async => await _fetchTermsAndConditions(),
    );
  }

  //change the visibility of textfield
  void _visibilityTextField() {
    setState(() {
      isSearchBarOpen = !isSearchBarOpen;
    });

    if (isSearchBarOpen) {
      termsAndConditionsFocus.requestFocus();
    }
  }

  Future<void> _fetchTermsAndConditions() async {
    setState(() {
      isLoading = true;
      termsAndConditions = null;
    });

    termsAndConditions = await termsAndConditionsController
        .getTermsAndConditions();

    if (termsAndConditions != null) {
      _isExpandedList = List<bool>.filled(
        termsAndConditions!.termItemList.length,
        false,
      );
      tempTermItems.clear();
      tempTermItems.addAll(termsAndConditions!.termItemList);
    }

    setState(() {
      isLoading = false;
    });
  }

  void searchQuery({String searchParam = ''}) {
    if (termsAndConditions == null) return;

    EasyDebounce.debounce('search', const Duration(milliseconds: 300), () {
      setState(() {
        tempTermItems.clear();
        if (searchParam.isNotEmpty) {
          tempTermItems.addAll(
            termsAndConditions!.termItemList.where((item) {
              return item.title.contains(searchParam) ||
                  item.term.contains(searchParam);
            }).toList(),
          );
        } else {
          tempTermItems.addAll(termsAndConditions!.termItemList);
        }
        _isExpandedList = List<bool>.filled(tempTermItems.length, false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var width = MediaQuery.of(context).size.width;

    return CustomScaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (!isSearchBarOpen)
              Expanded(
                child: Text(
                  'privacy_policy'.tr,
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.start,
                ),
              ),
            AnimatedCrossFade(
              duration: animationDurations,
              sizeCurve: Curves.easeInOut,
              firstChild: Opacity(
                opacity: isSearchBarOpen
                    ? 0
                    : 1, // Make the icon disappear when the search bar opens
                child: IgnorePointer(
                  ignoring:
                      isSearchBarOpen, // Disable interaction when the search bar is open
                  child: IconButton(
                    onPressed: () {
                      _visibilityTextField();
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
                        searchFocus: termsAndConditionsFocus,
                        search: (searchParam) =>
                            searchQuery(searchParam: searchParam),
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
                  searchTextEditingController.text = '';
                  searchQuery();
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
        backgroundColor: theme.colorScheme.surfaceContainerLowest,
      ),
      isContentLoading: isLoading,
      isContentFailed: termsAndConditions == null,
      backgroundColor: theme.colorScheme.surface,
      isSafeAreaBottom: false,
      onRefresh: () async => await _fetchTermsAndConditions(),
      errorBuilder: (BuildContext context) => CustomErrorWidget(
        onRetry: () async => await _fetchTermsAndConditions(),
      ),
      loadingBuilder: (BuildContext context) => const TermAndConditionShimmer(),
      bodyBuilder: (BuildContext context) => ListView(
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
                ? Padding(
                    padding: globalMargin * 6,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'iran_exchange_terms_and_conditions'.tr,
                          style: theme.textTheme.titleMedium!.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.start,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          termsAndConditions!.description ?? '',
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.start,
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  )
                : null,
          ),
          ListView.separated(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: tempTermItems.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: globalMargin * 6,
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      const BoxShadow(
                        color: Color.fromRGBO(
                          0,
                          0,
                          0,
                          0.07,
                        ), // rgba(0, 0, 0, 0.07)
                        blurRadius: 2, // same as spread in CSS
                        offset: Offset(0, 1), // x: 0, y: 1
                      ),
                    ],
                  ),
                  child: ExpansionTile(
                    minTileHeight: 49,
                    tilePadding: globalMargin * 6,
                    expansionAnimationStyle: const AnimationStyle(
                      duration: Duration(milliseconds: 500),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    collapsedShape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 5),
                              Text(
                                tempTermItems[index].title,
                                style: theme.textTheme.bodyLarge!.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.start,
                              ),
                              const SizedBox(height: 5),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Icon(
                          _isExpandedList[index]
                              ? Iconsax.arrow_up_2_linear
                              : Iconsax.arrow_down_1_linear,
                          color: theme.colorScheme.onSurface,
                        ),
                      ],
                    ),
                    showTrailingIcon: false,
                    // Control the expanded state
                    onExpansionChanged: (isExpanded) {
                      setState(() {
                        _isExpandedList[index] = isExpanded;
                      });
                    },
                    // Set the expanded state for this tile
                    initiallyExpanded: _isExpandedList[index],
                    children: [
                      TermAndConditionExpandItem(
                        terms: tempTermItems[index].term,
                      ),
                    ],
                  ),
                ),
              );
            },
            separatorBuilder: (context, index) => const SizedBox(height: 16),
          ),
        ],
      ),
      isNoContentToShow: tempTermItems.isEmpty,
      noContentToShowBuilder: (BuildContext context) => CustomNoItemSection(
        svg: Get.find<AssetsController>(
          tag: AllControllersKey.assetsControllerKey,
        ).getAsset(Assets.of(context).images.svgs.emptytickets_svg),
        text: 'no_terms_and_conditions_found'.tr,
      ),
    );
  }
}
