// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:get/get.dart';

// Project imports:
import '/../controllers/utils/size_controller.dart';
import '/../global_configs.dart';
import 'bottom_appbar_section.dart';
import 'custom_back_button.dart';
import 'custom_bottom_sheet.dart';

/// A highly customizable scaffold wrapper
class CustomScaffold extends StatelessWidget {
  /// AppBar related properties

  // If you don't need appBar at all
  final bool needNoAppBar;

  // Whether to center the title
  final bool appBarCenterTitle;

  // Show a loading indicator at AppBar bottom
  final bool? appBarBottomLoading;

  // Show divider under AppBar
  final bool? appBarBottomDivider;

  // Allow content behind AppBar (e.g. transparent AppBar)
  final bool extendBodyBehindAppBar;

  // Reactive loading indicator for AppBar bottom
  final RxBool? appBarBottomRxLoading;

  // Title text
  final String? appBarText;

  // Custom back button widget
  final Widget? appBarBackButton;

  // Title style
  final TextStyle? appBarTextStyle;

  // Fully custom AppBar
  final PreferredSizeWidget? appBar;

  // Right-side action buttons
  final List<Widget>? appBarActions;

  // Color for back button icon
  final Color? appBarBackButtonColor;

  // Back button callback
  final VoidCallback? appBarBackButtonTap;

  /// Note: To use [appBarBackgroundColor], set [appBarForceMaterialTransparency] = false
  final Color? appBarBackgroundColor;

  // Space between title appbar and back button
  final double? appBarTitleSpacing;

  // Force Material 3 transparency behavior
  final bool? appBarForceMaterialTransparency;

  // Whether to apply system overlay style (status bar)
  final bool needOverlayStyle;

  /// BottomSheet related properties

  // Custom bottom sheet widget
  final Widget? bottomSheet;

  // If you need width of screen bottom sheet;
  final bool bottomSheetNeedFullWidth;

  // Padding for bottom sheet
  final double? bottomSheetPaddingBottom;

  // Bottom sheet background color
  final Color? bottomSheetBackgroundColor;

  // Bottom sheet loader
  final Widget Function(BuildContext context)? bottomSheetLoadingBuilder;

  /// Builders for handling dynamic UI states

  // Main content
  final Widget Function(BuildContext context)? bodyBuilder;

  // Error content
  final Widget Function(BuildContext context)? errorBuilder;

  // Loading content
  final Widget Function(BuildContext context)? loadingBuilder;

  // Empty content
  final Widget Function(BuildContext context)? noContentToShowBuilder;

  // Flag for error state
  final bool? isContentFailed;

  // Flag for loading state
  final bool? isContentLoading;

  // Flag for empty state
  final bool? isNoContentToShow;

  // Scaffold background
  final Color? backgroundColor;

  // Scaffold bottomNavigationBar
  final Widget? bottomNavigationBar;

  // Below Scaffold background
  final Color? underneathBackgroundColor;

  // Body padding
  final EdgeInsetsGeometry? padding;

  // Floating Action Button
  final Widget? floatingActionButton;
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  /// SafeArea related properties

  // Apply SafeArea padding at top
  final bool isSafeAreaTop;

  // Apply SafeArea padding at bottom
  final bool isSafeAreaBottom;

  // Pull-to-refresh callback
  final Function? onRefresh;

  /// If [resizeToAvoidBottomInset] = false
  /// then the body is not resized when the onscreen keyboard appears,
  final bool resizeToAvoidBottomInset;

  /// Callback when user tries to pop (back navigation).
  /// Return `true` to allow pop, `false` to prevent.
  final bool canPop;
  final void Function(bool didPop, Object? result)? onPopInvokedWithResult;

  const CustomScaffold({
    super.key,
    // App bar related
    this.appBar,
    this.appBarText,
    this.appBarActions,
    this.appBarTextStyle,
    this.appBarBackButton,
    this.appBarTitleSpacing,
    this.appBarBackButtonTap,
    this.appBarBackgroundColor,
    this.appBarBottomRxLoading,
    this.appBarBackButtonColor,
    this.needNoAppBar = false,
    this.appBarCenterTitle = false,
    this.appBarBottomLoading = false,
    this.appBarBottomDivider = false,
    this.needOverlayStyle = true,
    this.extendBodyBehindAppBar = false,
    this.appBarForceMaterialTransparency,

    // Bottom sheet related
    this.bottomSheet,
    this.bottomSheetPaddingBottom,
    this.bottomSheetLoadingBuilder,
    this.bottomSheetBackgroundColor,
    this.bottomSheetNeedFullWidth = true,

    // Builders for dynamic UI states
    this.bodyBuilder,
    this.errorBuilder,
    this.loadingBuilder,
    this.noContentToShowBuilder,
    this.isNoContentToShow = false,
    this.isContentFailed = false,
    this.isContentLoading = false,

    // Scaffold related
    this.padding,
    this.backgroundColor,
    this.bottomNavigationBar,
    this.underneathBackgroundColor,

    // Floating action button related
    this.floatingActionButton,
    this.floatingActionButtonLocation,

    // SafeArea related
    this.isSafeAreaTop = false,
    this.isSafeAreaBottom = true,

    // Refresh related
    this.onRefresh,

    // Pop scop related
    this.canPop = true,
    this.onPopInvokedWithResult,
    this.resizeToAvoidBottomInset = true,
  });

  /// Builds default or custom loading indicator
  Widget _buildLoadingIndicator(BuildContext context) {
    return loadingBuilder?.call(context) ??
        const Center(child: CircularProgressIndicator());
  }

  /// Builds BottomSheet depending on state (loading, success, or null)
  Widget? _buildBottomSheet(BuildContext context) {
    double width = SizeController().getWidthOfScreen(context);

    //failed content
    if (isContentFailed ?? false || (isNoContentToShow ?? false)) {
      return null;
    }

    //loading content
    if (isContentLoading ?? false) {
      if (bottomSheetLoadingBuilder == null) return null;

      return CustomBottomSheet(
        backgroundColor: bottomSheetBackgroundColor,
        paddingBottom: bottomSheetPaddingBottom,
        child: bottomSheetNeedFullWidth
            ? SizedBox(width: width, child: bottomSheetLoadingBuilder!(context))
            : bottomSheetLoadingBuilder!(context),
      );
    }

    if (bottomSheet == null) return null;

    //main content
    return CustomBottomSheet(
      backgroundColor: bottomSheetBackgroundColor,
      paddingBottom: bottomSheetPaddingBottom,
      child: bottomSheetNeedFullWidth
          ? SizedBox(width: width, child: bottomSheet)
          : bottomSheet!,
    );
  }

  /// Handles which content to show based on flags:
  /// - Loading
  /// - Error
  /// - No content
  /// - Main body

  Widget _buildContent(BuildContext context) {
    if (isContentLoading ?? false) {
      return _buildLoadingIndicator(context);
    }

    if (errorBuilder != null && (isContentFailed ?? false)) {
      return errorBuilder!(context);
    }

    if (noContentToShowBuilder != null && (isNoContentToShow ?? false)) {
      //adding list view for enabling refreshing on no content
      return ListView(children: [noContentToShowBuilder!(context)]);
    }

    if (bodyBuilder != null) {
      double width = SizeController().getWidthOfScreen(context);
      double height = SizeController().getHeightOfScreen(context);

      return SizedBox(
        width: width,
        height: height,
        child: bodyBuilder!(context),
      );
    }

    return const SizedBox.shrink();
  }

  /// Refresh handler for pull-to-refresh
  Future<void> _handleRefresh() async {
    if (onRefresh != null) {
      onRefresh!();
    }
  }

  Color _getUnderneathBackgroundColor(ThemeData theme) {
    //if has precise underneathBackgroundColor
    if (underneathBackgroundColor != null) {
      return underneathBackgroundColor!;
    }

    //if has bottomSheet
    if (bottomSheet != null) {
      return bottomSheetBackgroundColor ??
          theme.bottomSheetTheme.backgroundColor ??
          theme.colorScheme.surface;
    }

    //other wise
    return theme.colorScheme.surface;
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);

    return Container(
      color: _getUnderneathBackgroundColor(theme),
      child: PopScope(
        canPop: canPop,
        onPopInvokedWithResult: onPopInvokedWithResult,
        child: SafeArea(
          top: isSafeAreaTop,
          bottom: isSafeAreaBottom,
          child: Scaffold(
            resizeToAvoidBottomInset: resizeToAvoidBottomInset,
            extendBodyBehindAppBar: extendBodyBehindAppBar,
            appBar: needNoAppBar
                ? null
                : appBar ??
                      AppBar(
                        title: Text(
                          appBarText ?? '',
                          style: appBarTextStyle ?? theme.textTheme.titleMedium,
                        ),
                        leading: CustomBackButton(
                          onTap:
                              appBarBackButtonTap ??
                              () => Navigator.of(context).pop(),
                          icon: appBarBackButton,
                        ),
                        backgroundColor:
                            appBarBackgroundColor ??
                            backgroundColor ??
                            theme.scaffoldBackgroundColor,
                        centerTitle: appBarCenterTitle,
                        actions: appBarActions,
                        bottom: BottomAppBarSection(
                          isLoading: appBarBottomLoading ?? false,
                          isDivider: appBarBottomDivider ?? false,
                          rxLoading: appBarBottomRxLoading,
                        ),
                        titleSpacing: appBarTitleSpacing,
                        forceMaterialTransparency:
                            appBarForceMaterialTransparency ?? true,
                        systemOverlayStyle: needOverlayStyle
                            ? getSystemOverlayStyle(context: context)
                            : null,
                      ),
            body: Container(
              padding: padding ?? EdgeInsets.zero,
              child: RefreshIndicator(
                strokeWidth: 2,
                color: theme.colorScheme.primaryContainer,
                backgroundColor: theme.colorScheme.primary,
                onRefresh: () async {
                  return await _handleRefresh();
                },
                notificationPredicate: (ScrollNotification notification) =>
                    onRefresh != null,
                child: _buildContent(context),
              ),
            ),
            bottomNavigationBar: bottomNavigationBar,
            backgroundColor: backgroundColor != null
                ? Color.alphaBlend(backgroundColor!, theme.colorScheme.surface)
                : theme.scaffoldBackgroundColor,
            floatingActionButton: floatingActionButton,
            floatingActionButtonLocation: floatingActionButtonLocation,
            bottomSheet: _buildBottomSheet(context),
          ),
        ),
      ),
    );
  }
}
