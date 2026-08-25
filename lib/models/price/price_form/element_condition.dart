class ElementCondition {
  // element: string;
  // from: number;
  // to: number;
  // value: number;
  // wageType: "fixed" | "percent";
  final String element;
  final num from;
  final num to;
  final num value;
  final String wageType;

  ElementCondition({
    required this.element,
    required this.from,
    required this.to,
    required this.value,
    required this.wageType,
  });

  factory ElementCondition.fromJson(Map<String, dynamic> json) {
    return ElementCondition(
      element: json['element'],
      from: json['from'] is String ? double.parse(json['from']) : json['from'],
      to: json['to'] is String ? double.parse(json['to']) : json['to'],
      value: json['value'] is String
          ? double.parse(json['value'])
          : json['value'],
      wageType: json['wage_type'],
    );
  }
}
