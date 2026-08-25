class InvoiceRowItemParams {
  final String price;
  final String? currency;
  final bool needToToman;
  final String? discount;

  InvoiceRowItemParams({
    required this.price,
    this.currency,
    this.needToToman = true,
    this.discount,
  });
}
