// Package imports:
import 'package:get/get.dart';

// Project imports:
import '../res/key/all_controllers_key.dart';
import 'authentication/auth_controller.dart';

/// Handles 401 (Forbidden) on authenticated requests: logs out the user,
/// shows a dialog that they were logged out automatically, and navigates
/// to login on confirm.
///
/// Returns [true] if the error was a 401 and was handled; [false] otherwise.

bool _isHandled = false;

Future<void> handleSessionExpired() async {
  final authController = Get.find<AuthController>(
    tag: AllControllersKey.authControllerKey,
  );
  // if not auth, no need to handle expired :)
  if (!authController.isAuth) return;

  if (_isHandled) return;

  _isHandled = true;

  try {
    // Prefer refresh over immediate logout when the access token is invalid.
    bool refreshResult = await authController.casAuthController
        .generateTokens();

    // if refresh success, then reschedule the proactive refresh timer with the new expiry.
    if (refreshResult) {
      await authController.casAuthController.autoLogout();
      return;
    }

    //logout user if not refreshed successfully
    authController.logout();
  } finally {
    _isHandled = false;
  }
}
