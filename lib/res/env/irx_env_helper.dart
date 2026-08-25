// Project imports:
import 'irx_env.dart';
import 'irx_env_key.dart';

/// A singleton to hold the environment instance for the iranexchange app.
class IrxEnvHelper {
  static bool _initialized = false;

  static Map<String, String> _values = const {};

  /// Private constructor to prevent direct instantiation.
  IrxEnvHelper._();

  /// Initialize with a provided DotEnv instance (from super app or local .env)
  static void init() {
    if (_initialized) return;
    _values = <String, String>{
      IrxEnvKey.casUrl.key: IrxEnv.casUrl,
      IrxEnvKey.baseUrl.key: IrxEnv.baseUrl,
      IrxEnvKey.clientId.key: IrxEnv.clientId,
      IrxEnvKey.secretKey.key: IrxEnv.secretKey,
      IrxEnvKey.walletUrl.key: IrxEnv.walletUrl,
      IrxEnvKey.surveyUrl.key: IrxEnv.surveyUrl,
      IrxEnvKey.strapiUrl.key: IrxEnv.strapiUrl,
      IrxEnvKey.cryptoUrl.key: IrxEnv.cryptoUrl,
      IrxEnvKey.serverType.key: IrxEnv.serverType,
      IrxEnvKey.goftinoUrl.key: IrxEnv.goftinoUrl,
      IrxEnvKey.arCaptchaUrl.key: IrxEnv.arCaptchaUrl,
      IrxEnvKey.sharedStorageUrl.key: IrxEnv.sharedStorageUrl,
      IrxEnvKey.arCaptchaSiteKey.key: IrxEnv.arCaptchaSiteKey,
      IrxEnvKey.referralCodeRegisterUrl.key: IrxEnv.referralCodeRegisterUrl,
    };

    _initialized = true;
  }

  static void _ensureInitialized() {
    if (_initialized) return;
    throw Exception('IrxEnv not initialized! Call IrxEnvHelper.init() first.');
  }

  /// Get value by string key
  static String? getByKey(String key) {
    _ensureInitialized();
    String? value = _values[key];

    if (value == null || value.trim().isEmpty) return null;
    return value;
  }

  /// Get value by enum key
  static String? get(IrxEnvKey key) => getByKey(key.key);

  /// Optional: require() for non-null values
  static String require(IrxEnvKey key) {
    String? value = get(key);

    if (value == null || value.isEmpty) {
      throw Exception('Missing environment variable: ${key.key}');
    }
    return value;
  }
}
