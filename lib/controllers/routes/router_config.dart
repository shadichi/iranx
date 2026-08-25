// Package imports:
import 'package:go_router/go_router.dart';

abstract class BaseConfig {
  Map<String, dynamic> toMap();
  void validate();
}

// ----------------- RouterConfig ----------------- //
abstract class RouterConfig extends BaseConfig {
  String? get source;

  GoRouter? get router;

  @override
  void validate() {
    if (router == null) {
      throw Exception('Router cannot be null');
    }
  }
}

class DefaultRouterConfig extends RouterConfig {
  @override
  final String? source;
  @override
  final GoRouter? router;

  DefaultRouterConfig({this.router, this.source});

  @override
  Map<String, dynamic> toMap() => {'router': router, 'source': source};
}

// ----------------- AuthConfig ----------------- //
abstract class AuthConfig extends BaseConfig {
  Future<bool> Function()? logoutFromSuperApp;

  @override
  void validate() {}
}

class DefaultAuthConfig extends AuthConfig {
  @override
  Future<bool> Function()? logoutFromSuperApp;

  DefaultAuthConfig({this.logoutFromSuperApp});

  @override
  Map<String, dynamic> toMap() => {};
}

// ----------------- ThemeConfig ----------------- //
abstract class ThemeConfig extends BaseConfig {
  Future<void> Function()? changeTheme;

  @override
  void validate() {}
}

class DefaultThemeConfig extends ThemeConfig {
  @override
  Future<void> Function()? changeTheme;

  DefaultThemeConfig({this.changeTheme});

  @override
  Map<String, dynamic> toMap() => {};
}

// ----------------- NavigationConfig ----------------- //
abstract class NavigationConfig extends BaseConfig {
  Future<void> Function()? handleBackToIraniCard;

  @override
  void validate() {}
}

class DefaultNavigationConfig extends NavigationConfig {
  @override
  Future<void> Function()? handleBackToIraniCard;

  DefaultNavigationConfig({this.handleBackToIraniCard});

  @override
  Map<String, dynamic> toMap() => {};
}
