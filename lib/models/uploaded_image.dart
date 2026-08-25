class UploadedImage {
  String id;
  String url;

  UploadedImage({required this.id, required this.url});

  factory UploadedImage.fromJson(Map<String, dynamic> json) {
    return UploadedImage(id: json['_id'], url: json['url']);
  }
}
