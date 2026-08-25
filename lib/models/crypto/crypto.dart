// Project imports:
import '../price/price_form/price_form.dart';
import '/../res/common/universal_converter.dart';
import 'crypto_network.dart';
import 'custodial_wallet.dart';
import 'quotation.dart';

class Crypto {
  final String id;
  final String name;
  final String nameFa;
  final String symbol;
  final String slug;
  num dollarPrice;
  final bool isSellToCustomerActive;
  final bool isBuyFromCustomerActive;
  final bool isCryptoManActive;
  final String imageUrl;
  final List<CryptoNetwork> buyFromIraniCardNetworks;
  final List<CryptoNetwork> sellToIraniCardNetworks;
  final List<CryptoNetwork> cryptoManNetworks;
  final List<Quotation> recentPrices;
  final String? description;

  // sell to iranicard
  final num minBuyFromCustomer;
  final num maxBuyFromCustomer;

  // buy from iranicard
  final num minSellToCustomer;
  final num maxSellToCustomer;

  // crypto man (fast sell)
  final num minCryptoMan;
  final num maxCryptoMan;

  final num sellToCustomerCurrencyPrice;
  final num buyFromCustomerCurrencyPrice;
  final num cryptoManCurrencyPrice;
  final num binanceMinTrade;
  final bool orderBook;
  final String? categoryName;

  //price maker wage related
  final bool isPriceMakerActive;
  final PriceForm? buyFromCustomerPriceForm;
  final PriceForm? sellToCustomerPriceForm;
  final PriceForm? cryptoManPriceForm;

  //custodial wallet
  CustodialWallet custodialWallet;
  final bool isTransferToCustodialWalletActive;
  final bool isSellToCustodialWalletActive;

  //stock status
  final String? stockLabel;
  final String? stockStatus;
  final String? stockDescription;

  Crypto({
    required this.id,
    required this.name,
    required this.nameFa,
    required this.symbol,
    required this.slug,
    required this.dollarPrice,
    required this.isSellToCustomerActive,
    required this.isBuyFromCustomerActive,
    required this.imageUrl,
    required this.buyFromIraniCardNetworks,
    required this.sellToIraniCardNetworks,
    required this.recentPrices,
    required this.description,
    required this.minBuyFromCustomer,
    required this.maxBuyFromCustomer,
    required this.minSellToCustomer,
    required this.maxSellToCustomer,
    required this.sellToCustomerCurrencyPrice,
    required this.buyFromCustomerCurrencyPrice,
    required this.isCryptoManActive,
    required this.cryptoManCurrencyPrice,
    required this.minCryptoMan,
    required this.maxCryptoMan,
    required this.cryptoManNetworks,
    required this.binanceMinTrade,
    required this.orderBook,
    this.categoryName,
    required this.isPriceMakerActive,
    required this.buyFromCustomerPriceForm,
    required this.sellToCustomerPriceForm,
    required this.cryptoManPriceForm,
    required this.isTransferToCustodialWalletActive,
    required this.isSellToCustodialWalletActive,
    required this.custodialWallet,
    required this.stockLabel,
    required this.stockStatus,
    required this.stockDescription,
  });

  factory Crypto.fromJson(Map<String, dynamic> json) {
    return Crypto(
      id: DynamicConverter.toStringValue(json['_id']),
      name: DynamicConverter.toStringValue(json['name']),
      nameFa: DynamicConverter.toStringValue(json['fa_name']),
      symbol: DynamicConverter.toStringValue(json['symbol']),
      slug: DynamicConverter.toStringValue(json['slug']),
      dollarPrice: DynamicConverter.toNumValue(json['dollar_price']),
      isSellToCustomerActive: json['is_sell_to_customer_active'] == 1
          ? true
          : false,
      isBuyFromCustomerActive: json['is_buy_from_customer_active'] == 1
          ? true
          : false,
      imageUrl: DynamicConverter.toStringValue(json['logo']),
      buyFromIraniCardNetworks:
          (json['buy_from_iranicard_network_list'] as List)
              .map<CryptoNetwork>((network) => CryptoNetwork.fromJson(network))
              .toList(),
      sellToIraniCardNetworks: (json['sell_to_iranicard_network_list'] as List)
          .map<CryptoNetwork>((network) => CryptoNetwork.fromJson(network))
          .toList(),
      recentPrices: json['quotation'] == null
          ? []
          : (json['quotation'] is List)
          ? (json['quotation'])(
              json['quotation'] as List,
            ).map<Quotation>((network) => Quotation.fromJson(network)).toList()
          : [Quotation.fromJson(json['quotation'])],
      description: DynamicConverter.toStringValue(
        json['instructional_description'],
      ),
      minBuyFromCustomer: DynamicConverter.toNumValue(
        json['min_buy_from_customer'],
      ),
      maxBuyFromCustomer: DynamicConverter.toNumValue(
        json['max_buy_from_customer'],
      ),
      minSellToCustomer: DynamicConverter.toNumValue(
        json['min_sell_to_customer'],
      ),
      maxSellToCustomer: DynamicConverter.toNumValue(
        json['max_sell_to_customer'],
      ),
      sellToCustomerCurrencyPrice: DynamicConverter.toNumValue(
        json['buy_from_iranicard_currency_price'],
      ),
      buyFromCustomerCurrencyPrice: DynamicConverter.toNumValue(
        json['sell_to_iranicard_currency_price'],
      ),
      binanceMinTrade: DynamicConverter.toNumValue(
        json['binance_minimum_trade_amount'],
      ),
      orderBook: DynamicConverter.toBoolValue(json['order_book']),
      isCryptoManActive: json['is_fast_sell_to_customer_active'] == 1
          ? true
          : false,
      cryptoManCurrencyPrice: DynamicConverter.toNumValue(
        json['fast_sell_to_iranicard_currency_price'],
      ),
      minCryptoMan: DynamicConverter.toNumValue(
        json['min_fast_sell_to_customer'],
      ),
      maxCryptoMan: DynamicConverter.toNumValue(
        json['max_fast_sell_to_customer'],
      ),
      cryptoManNetworks: json['fast_sell_to_iranicard_network_list'] == null
          ? []
          : (json['fast_sell_to_iranicard_network_list'] as List)
                .map<CryptoNetwork>(
                  (network) => CryptoNetwork.fromJson(network),
                )
                .toList(),
      categoryName: DynamicConverter.toNullableStringValue(
        json['category_name'],
      ),
      isPriceMakerActive: json["is_price_maker_active"] == 1 ? true : false,
      buyFromCustomerPriceForm: json['sell_priceForm'] != null
          ? PriceForm.fromJson(json['sell_priceForm'])
          : null,
      sellToCustomerPriceForm: json['buy_priceForm'] != null
          ? PriceForm.fromJson(json['buy_priceForm'])
          : null,
      cryptoManPriceForm: json['fast_sell_priceForm'] != null
          ? PriceForm.fromJson(json['fast_sell_priceForm'])
          : null,
      isSellToCustodialWalletActive:
          json['is_sell_to_custodial_wallet_active'] == 1 ? true : false,
      isTransferToCustodialWalletActive:
          json['is_transfer_to_custodial_wallet_active'] == 1 ? true : false,
      custodialWallet: CustodialWallet.fromJson(json['custodial_wallet']),
      stockLabel: DynamicConverter.toNullableStringValue(json['stock_label']),
      stockStatus: DynamicConverter.toNullableStringValue(json['stock_status']),
      stockDescription: DynamicConverter.toNullableStringValue(
        json['stock_description'],
      ),
    );
  }
}
