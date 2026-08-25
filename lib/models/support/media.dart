class Media {
  final String url;
  final String name;

  Media({required this.url, required this.name});

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(url: json['url'], name: json['orginal_name'] ?? '');
  }
}
