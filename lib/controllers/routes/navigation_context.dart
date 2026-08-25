// Project imports:
import '../iran_exchange_config_manager.dart';

class NavigationContext {
  static final NavigationContext _instance = NavigationContext._internal();
  factory NavigationContext() => _instance;
  NavigationContext._internal();

  final String _currentModule = 'iranexchange';

  // ✅ Resolve path based on context
  String resolvePath(String path) {
    // Already prefixed? → keep as-is
    if (path.startsWith('/$_currentModule')) {
      return path;
    }

    // Relative or module-relative path → prefix
    final module = _currentModule;

    if (IranExchangeConfigManager.config.isSuperApp) {
      // Ensure path starts with '/'
      final cleanPath = path.startsWith('/') ? path : '/$path';
      return '/$module$cleanPath';
    }

    // StandAlone path, no prefix
    return path.startsWith('/') ? path : '/$path';
  }

  String? resolveNamedRoute(String name) {
    if (name.contains('.')) return name; // already scoped

    final module = _currentModule;
    if (IranExchangeConfigManager.config.isSuperApp) {
      return '$module.$name';
    }
    return name;
  }
}
