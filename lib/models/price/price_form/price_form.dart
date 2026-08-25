// Project imports:
import '../fee.dart';
import 'price_form_element.dart';
import 'related_currency.dart';
import 'weight_condition.dart';

class PriceForm {
  // baseCurrency: {
  // 	price: number;
  // } | null;
  // elements: IPriceMakerElements;
  // relatedCurrencies: IRelatedCurrencies[];

  // weight: IPriceMakerWeightConditions[] | null;
  // selectedPaymentMethods?: ISupportableGateway[];
  // selectedPaymentMethodsForCurrency?: IselectedPaymentMethodsForCurrency[];
  // bankFeeDeduction?: IBankFeeDeduction[];
  // wageBaseCurrency?: IWageBaseCurrency[];
  final num? baseCurrencyPrice;
  final PriceFormElement priceFormElement;
  final List<RelatedCurrency> relatedCurrencies;
  final List<WeightCondition> weightConditions;
  final List<Fee>? fees;

  PriceForm({
    this.baseCurrencyPrice,
    required this.priceFormElement,
    required this.relatedCurrencies,
    required this.weightConditions,
    this.fees,
  });

  factory PriceForm.fromJson(Map<String, dynamic> json) {
    return PriceForm(
      baseCurrencyPrice: json['base_currency'] != null
          ? json['base_currency']['price'] as num
          : null,
      priceFormElement: PriceFormElement.fromJson(json['elements']),
      relatedCurrencies: json['related_currencies'] != null
          ? (json['related_currencies'] as List)
                .map((e) => RelatedCurrency.fromJson(e))
                .toList()
          : [],
      weightConditions: json['weight'] != null
          ? (json['weight'] as List)
                .map((e) => WeightCondition.fromJson(e))
                .toList()
          : [],
      fees: json['fees'] != null
          ? (json['fees'] as List).map((e) => Fee.fromJson(e)).toList()
          : [],
    );
  }
}

PriceForm defaultPriceForm = PriceForm(
  baseCurrencyPrice: null,
  priceFormElement: defaultPriceFormElement,
  relatedCurrencies: [],
  weightConditions: [],
);
