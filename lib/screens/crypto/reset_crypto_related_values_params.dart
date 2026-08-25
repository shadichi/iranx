class ResetCryptoRelatedValuesParams {
  final bool networkReset;
  final bool needPriceReset;
  final bool orderTypeReset;
  final bool resetEnteredValues;
  final bool needResetBuyType;
  final bool needResetSellType;
  final bool needResetInitialNetwork;

  ResetCryptoRelatedValuesParams({
    this.networkReset = true,
    this.needPriceReset = true,
    this.orderTypeReset = false,
    this.resetEnteredValues = true,
    this.needResetBuyType = true,
    this.needResetSellType = true,
    this.needResetInitialNetwork = true,
  });

  // copy with
  ResetCryptoRelatedValuesParams copyWith({
    bool? networkReset,
    bool? needPriceReset,
    bool? orderTypeReset,
    bool? resetEnteredValues,
    bool? needResetBuyType,
    bool? needResetSellType,
    bool? needResetInitialNetwork,
  }) => ResetCryptoRelatedValuesParams(
    networkReset: networkReset ?? this.networkReset,
    needPriceReset: needPriceReset ?? this.needPriceReset,
    orderTypeReset: orderTypeReset ?? this.orderTypeReset,
    resetEnteredValues: resetEnteredValues ?? this.resetEnteredValues,
    needResetBuyType: needResetBuyType ?? this.needResetBuyType,
    needResetSellType: needResetSellType ?? this.needResetSellType,
    needResetInitialNetwork:
        needResetInitialNetwork ?? this.needResetInitialNetwork,
  );

  // default values
  ResetCryptoRelatedValuesParams get defaultValues =>
      ResetCryptoRelatedValuesParams(
        networkReset: true,
        needPriceReset: true,
        orderTypeReset: false,
        resetEnteredValues: true,
        needResetBuyType: true,
        needResetSellType: true,
        needResetInitialNetwork: true,
      );
}
