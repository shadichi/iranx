// Flutter imports:
import 'package:flutter/services.dart';

class FontController {
  FontController._();

  static Future<void>? _estedadLoadFuture;
  static Future<void>? _iconsaxLoadFuture;

  static const String _estedadAssets = 'assets/fonts/Estedad.ttf';

  static const String _iconSaxCandidateAssets =
      'assets/fonts/Flutter-Iconsax.ttf';

  /// Load all Estedad font weights
  static Future<void> loadEstedad() async {
    _estedadLoadFuture ??= _loadEstedadImpl();
    await _estedadLoadFuture;
  }

  /// Load all Iconsax font weights
  static Future<void> loadIconSax() async {
    _iconsaxLoadFuture ??= _loadIconSaxImpl();
    await _iconsaxLoadFuture;
  }

  /// Load all app fonts without blocking startup flow.
  static Future<void> loadAllFonts() async {
    await Future.wait([loadEstedad(), loadIconSax()]);
  }

  static Future<void> _loadEstedadImpl() async {
    final loader = FontLoader('Estedad');
    loader.addFont(rootBundle.load(_estedadAssets));
    await loader.load();
  }

  static Future<void> _loadIconSaxImpl() async {
    final loader = FontLoader('Iconsax');
    loader.addFont(rootBundle.load(_iconSaxCandidateAssets));
    await loader.load();
  }
}
