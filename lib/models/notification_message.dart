class NotificationMessage {
  final String title;
  final String body;
  final Object? data;

  NotificationMessage({
    required this.title,
    required this.body,
    required this.data,
  });

  @override
  String toString() {
    return "$body - $title - ${data.toString()}";
  }
}
