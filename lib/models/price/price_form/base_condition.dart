class BaseCondition {
  final num to;
  final num from;
  final num percent;
  final num constant;

  BaseCondition({
    required this.to,
    required this.from,
    required this.percent,
    required this.constant,
  });

  factory BaseCondition.fromJson(Map<String, dynamic> json) {
    return BaseCondition(
      to: json['to'],
      from: json['from'],
      percent: json['percent'],
      constant: json['constant'],
    );
  }
}
