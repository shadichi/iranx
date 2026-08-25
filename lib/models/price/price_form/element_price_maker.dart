class ElementPriceMaker {
  // type: "number" | "select";
  // valueType: IElementsPrice["type"] extends "number" ? "user" | "constant" : "constant";
  // value: string | null; // shown as placeholder if valueType is user
  // valueArray: [] | string[];

  final String type;
  final String valueType;
  final String? value;
  final List<String>? valueArray;

  ElementPriceMaker({
    required this.type,
    required this.valueType,
    required this.value,
    required this.valueArray,
  });

  factory ElementPriceMaker.fromJson(Map<String, dynamic> json) {
    return ElementPriceMaker(
      type: json['type'],
      valueType: json['value_type'],
      value: json['value'] is int ? json['value'].toString() : json['value'],
      valueArray: json['value_array'].cast<String>(),
    );
  }
}

ElementPriceMaker defaultElementPrice = ElementPriceMaker(
  type: 'number',
  valueType: 'constant',
  value: null,
  valueArray: [],
);
