class Gateway {
  final String id;
  final String slug;
  final String name;
  final bool isDefault;
  final String imageUrl;
  final num paymentLimit;

  Gateway({
    required this.id,
    required this.slug,
    required this.name,
    required this.isDefault,
    required this.imageUrl,
    required this.paymentLimit,
  });

  factory Gateway.fromJson(Map<String, dynamic> json) {
    return Gateway(
      id: json['_id'],
      slug: json['slug'],
      name: json['name'],
      isDefault: json['is_default'] == 1,
      imageUrl: json['media'] == null ? '' : json['media']['url'],
      paymentLimit: json['payment_gateway_max'],
    );
  }
}
