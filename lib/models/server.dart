// Project imports:
import '../res/env/irx_env_helper.dart';
import '../res/env/irx_env_key.dart';

class Server {
  final String baseUrl;
  final String serverAddress;
  final String serverAddressV2;
  final String serverAddressWithoutV;
  final String serverAddressCas;
  final String appServerAddress;
  final String cryptoServerAddress;
  final String swapServerAddress;
  final String walletOtpServerAddress;
  final String sharedStorageServerAddress;
  final String strapiServerAddress;
  final String clientId;
  final String secretKey;
  final String goftinoUrl;
  final String arCaptchaSiteKey;

  Server({required this.baseUrl})
    : serverAddress = '$baseUrl/api/v1/',
      serverAddressV2 = '$baseUrl/api/v2/',
      serverAddressWithoutV = '$baseUrl/api/',
      serverAddressCas = _getCasServerAddress,
      appServerAddress = '$baseUrl/app/',
      cryptoServerAddress = _getCryptoServerAddress,
      swapServerAddress = '${_getCryptoServerAddress}user/swap/',
      walletOtpServerAddress = _getWalletOtpServerAddress,
      sharedStorageServerAddress = _getSharedStorageServerAddress,
      strapiServerAddress = _getStrapiServerAddress,
      clientId = _getClientId,
      secretKey = _getSecretKey,
      goftinoUrl = IrxEnvHelper.get(IrxEnvKey.goftinoUrl) ?? '',
      arCaptchaSiteKey = _getSiteKey;

  static String get _getClientId =>
      IrxEnvHelper.get(IrxEnvKey.clientId)?.trim() ?? '';

  static String get _getSecretKey =>
      IrxEnvHelper.get(IrxEnvKey.secretKey)?.trim() ?? '';

  static String get _getCasServerAddress =>
      IrxEnvHelper.get(IrxEnvKey.casUrl)?.trim() ?? '';

  static String get _getSiteKey =>
      IrxEnvHelper.get(IrxEnvKey.arCaptchaSiteKey)?.trim() ?? '';

  static String get _getCryptoServerAddress =>
      IrxEnvHelper.get(IrxEnvKey.cryptoUrl)?.trim() ?? '';

  static String get _getWalletOtpServerAddress =>
      IrxEnvHelper.get(IrxEnvKey.walletUrl)?.trim() ?? '';

  static String get _getSharedStorageServerAddress =>
      IrxEnvHelper.get(IrxEnvKey.sharedStorageUrl)?.trim() ?? '';

  static String get _getStrapiServerAddress =>
      IrxEnvHelper.get(IrxEnvKey.strapiUrl)?.trim() ?? '';
}
