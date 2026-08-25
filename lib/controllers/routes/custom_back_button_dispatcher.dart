// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../models/route/routes_name.dart';
import 'app_navigator.dart';

// Handle back press when the user presses back in IranExchange app routes
class CustomBackButtonDispatcher extends RootBackButtonDispatcher {
  @override
  Future<bool> didPopRoute() async {
    //TODO: check for modal or dialouge opening should be implemented here

    final Uri uri = AppNavigator.getCurrentUri();

    final mainNavigationRoutes = [
      RoutesName.tradeScreen,
      RoutesName.marketScreen,
      RoutesName.walletScreen,
      RoutesName.profileScreen,
      RoutesName.ticketsScreen,
      RoutesName.termAndConditionScreen,
      RoutesName.faqScreen,
    ];

    // Handle the back button based on the current route
    if (AppNavigator.canPop()) {
      return _handlePoppableRoutes(uri, mainNavigationRoutes);
    } else {
      return _handleNonPoppableRoutes(uri);
    }
  }

  /// Handles routes that can be popped.
  Future<bool> _handlePoppableRoutes(
    Uri uri,
    List<String> mainNavigationRoutes,
  ) async {
    if (_isTradeScreen(uri)) {
      return _handleTradeScreen(uri);
    } else if (mainNavigationRoutes.any(
      (route) => uri.path.contains("/$route"),
    )) {
      return _navigateToHome();
    } else {
      return super.didPopRoute();
    }
  }

  /// Handles routes that cannot be popped.
  Future<bool> _handleNonPoppableRoutes(Uri uri) async {
    if (uri.path == "/${RoutesName.masheScreen}") {
      return true; // Block back press in Mashe screen
    } else if (uri.path == "/${RoutesName.homeScreen}") {
      return super.didPopRoute(); // Allow back press in Home screen
    } else {
      return _navigateToHome();
    }
  }

  /// Determines if the current route is the Trade screen.
  bool _isTradeScreen(Uri uri) {
    return uri.path.contains("/${RoutesName.tradeScreen}");
  }

  /// Handles navigation for the Trade screen.
  Future<bool> _handleTradeScreen(Uri uri) async {
    if (uri.path.contains(RoutesName.factorInvoiceScreen)) {
      return super.didPopRoute(); // Pop normally if on the Invoice screen
    } else {
      return _navigateToHome(); // Navigate to Home screen otherwise
    }
  }

  /// Navigates to the Home screen.
  Future<bool> _navigateToHome() async {
    AppNavigator.go(route: '/${RoutesName.homeScreen}');
    return true;
  }
}
