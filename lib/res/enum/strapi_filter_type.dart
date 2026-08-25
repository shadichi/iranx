enum StrapiFaqType { support, wallet, ticket, withdrawal, deposit, coin, swap }

// Define an enum for filter types
enum StrapiFaqFilterType {
  question,
  faqType,
  faqCategory,
  coinName;

  String toQueryString(String value) {
    return '[$name][slug][\$eq]=$value';
  }

  //populate[faqCategory][populate]=icon
  String toPopulateString(String value) {
    return '[$name][populate]=$value';
  }
}
