class NotificationRedirectHelper {
  final String url;

  NotificationRedirectHelper({required this.url});

  factory NotificationRedirectHelper.fromParamsUri(Uri uri) {
    return NotificationRedirectHelper(url: uri.toString());
  }
}
