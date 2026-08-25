// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '/../res/enum/custom_snackbar_position.dart';
import '/../widgets/custom_snack_bar/raw_snack_bar.dart';

List<CustomSnackBar> _snackBar = [];

int _snackBarShowCount = 0;

/// Maximum number of snack bars to show at a time
const int maxSnackBars = 3;

class CustomSnackBar {
  /// Duration of SnackBar when autoDismiss is true
  final Duration snackbarDuration;

  /// Position of SnackBar
  final CustomSnackbarPosition position;

  /// Set true to dismiss SnackBar automatically based on snackbarDuration
  final bool autoDismiss;

  /// Pass the widget inside builder context
  final WidgetBuilder builder;

  /// Duration of animated transitions
  final Duration animationDuration;

  /// Animation Curve
  final Curve? animationCurve;

  /// Info on each snackbar
  late final SnackBarInfo info;

  /// Initialize Delight SnackBar with required parameters
  CustomSnackBar({
    this.snackbarDuration = const Duration(milliseconds: 5000),
    this.position = CustomSnackbarPosition.bottom,
    required this.builder,
    this.animationDuration = const Duration(milliseconds: 700),
    this.autoDismiss = false,
    this.animationCurve,
  }) : assert(
         snackbarDuration.inMilliseconds > animationDuration.inMilliseconds,
       );

  /// Remove individual SnackBar on dismiss
  void remove() {
    info.entry.remove();
    _snackBar.removeWhere((element) => element == this);

    /// Decrement the counter when removed
    _snackBarShowCount--;
  }

  /// Push the snackbar in current context
  void show(BuildContext context) {
    if (_snackBarShowCount >= maxSnackBars) {
      /// Do not show the snackbar if the limit is reached
      return;
    }

    OverlayState overlayState = Navigator.of(context).overlay!;
    info = SnackBarInfo(
      key: GlobalKey<RawSnackBarState>(),
      createdAt: DateTime.now(),
    );

    info.entry = OverlayEntry(
      builder: (_) => RawSnackBar(
        key: info.key,
        animationDuration: animationDuration,
        snackbarPosition: position,
        animationCurve: animationCurve,
        autoDismiss: autoDismiss,
        getPosition: () => calculatePosition(_snackBar, this),
        getScaleFactor: () => calculateScaleFactor(_snackBar, this),
        snackbarDuration: snackbarDuration,
        onRemove: remove,
        child: builder.call(context),
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _snackBar.add(this);

      /// Increment the counter when a new snackbar is shown
      _snackBarShowCount++;

      overlayState.insert(info.entry);
    });
  }

  /// Remove all the snackbar in the context
  static void removeAll() {
    for (int i = 0; i < _snackBar.length; i++) {
      _snackBar[i].info.entry.remove();
    }
    _snackBar.removeWhere((element) => true);

    /// Reset the counter when all snackbars are removed
    _snackBarShowCount = 0;
  }
}

/// Snackbar info class
class SnackBarInfo {
  late final OverlayEntry entry;
  final GlobalKey<RawSnackBarState> key;
  final DateTime createdAt;

  SnackBarInfo({required this.key, required this.createdAt});

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is SnackBarInfo &&
        other.entry == entry &&
        other.key == key &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => entry.hashCode ^ key.hashCode ^ createdAt.hashCode;
}

/// Get all the snackBar which currently on context
extension Cleaner on List<CustomSnackBar> {
  /// clean function to iterate over snackBar which are in context
  List<CustomSnackBar> clean() {
    return where((element) => element.info.key.currentState != null).toList();
  }
}

/// The gap between stack of cards
int gapBetweenCard = 15;

/// calculate position of old cards based on current position
double calculatePosition(List<CustomSnackBar> snackBar, CustomSnackBar self) {
  if (snackBar.isNotEmpty && self != snackBar.last) {
    final box = self.info.key.currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      return gapBetweenCard * (snackBar.length - snackBar.indexOf(self) - 1);
    }
  }
  return 0;
}

/// rescale the old cards based on its position
double calculateScaleFactor(
  List<CustomSnackBar> snackBar,
  CustomSnackBar current,
) {
  int index = snackBar.indexOf(current);
  int indexValFromLast = snackBar.length - 1 - index;
  double factor = indexValFromLast / 25;
  double res = 0.97 - factor;
  return res < 0 ? 0 : res;
}
