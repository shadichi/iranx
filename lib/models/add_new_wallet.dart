//use this model for `add new wallet` api in crypto wallet controller

class AddNewWallet {
  final String walletAddress;
  final String network;
  final String cryptoSymbol;
  final String walletName;
  final bool needMemoTag;
  final String memoTag;

  AddNewWallet({
    required this.walletAddress,
    required this.network,
    required this.cryptoSymbol,
    required this.walletName,
    required this.needMemoTag,
    this.memoTag = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'address': walletAddress,
      'network': network,
      'symbol': cryptoSymbol,
      'title': walletName,
      if (needMemoTag) 'memo': memoTag,
    };
  }
}
