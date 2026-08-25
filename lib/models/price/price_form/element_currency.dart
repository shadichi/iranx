class ElementCurrency {
  // 	name: string;
  // type: "select";
  // valueType: "user" | "constant";
  // value: null;
  // valueArray: string[]; // array of currency ids
  final String name;
  final String type = 'select';
  final String valueType;
  //final String value;
  final List<String> valueArray;

  ElementCurrency({
    required this.name,
    required this.valueType,
    //required this.value,
    required this.valueArray,
  });

  factory ElementCurrency.fromJson(Map<String, dynamic> json) {
    return ElementCurrency(
      name: json['name'],
      valueType: json['value_type'],
      //value: json['value'],
      valueArray: json['value_array'].cast<String>(),
    );
  }
}

ElementCurrency defaultElementCurrency = ElementCurrency(
  name: 'currency',
  valueType: 'constant',
  //value: null,
  valueArray: [],
);
