// Project imports:
import 'element_condition.dart';
import 'element_currency.dart';
import 'element_price_maker.dart';

class PriceFormElement {
  // items: {
  // 	price: IElementsPrice;
  // 	currency: IElementsCurrency;
  // };
  // conditions: IPriceMakerConditions[];

  final ElementPriceMaker price;
  final ElementCurrency currency;
  final List<ElementCondition> conditions;

  PriceFormElement({
    required this.price,
    required this.currency,
    required this.conditions,
  });

  factory PriceFormElement.fromJson(Map<String, dynamic> json) {
    List<ElementCondition> conditions = [];
    for (var condition in json['conditions']) {
      conditions.add(ElementCondition.fromJson(condition));
    }
    return PriceFormElement(
      price: ElementPriceMaker.fromJson(json['items']['price']),
      currency: ElementCurrency.fromJson(json['items']['currency']),
      conditions: conditions,
    );
  }
}

PriceFormElement defaultPriceFormElement = PriceFormElement(
  price: defaultElementPrice,
  currency: defaultElementCurrency,
  conditions: [],
);
