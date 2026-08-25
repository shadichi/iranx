// Package imports:
import 'package:envied/envied.dart';

part 'irx_env.g.dart';

@Envied(path: '.env')
abstract class IrxEnv {
  @EnviedField(varName: 'SERVER_TYPE')
  static const String serverType = _IrxEnv.serverType;

  @EnviedField(varName: 'BASE_URL')
  static const String baseUrl = _IrxEnv.baseUrl;

  @EnviedField(varName: 'WALLET_URL')
  static const String walletUrl = _IrxEnv.walletUrl;

  @EnviedField(varName: 'SHARED_STORAGE_URL')
  static const String sharedStorageUrl = _IrxEnv.sharedStorageUrl;

  @EnviedField(varName: 'GOFTINO_URL')
  static const String goftinoUrl = _IrxEnv.goftinoUrl;

  @EnviedField(varName: 'REFERRAL_CODE_REGISTER_URL')
  static const String referralCodeRegisterUrl = _IrxEnv.referralCodeRegisterUrl;

  @EnviedField(varName: 'SURVEY_URL')
  static const String surveyUrl = _IrxEnv.surveyUrl;

  @EnviedField(varName: 'STRAPI_URL')
  static const String strapiUrl = _IrxEnv.strapiUrl;

  @EnviedField(varName: 'CRYPTO_URL')
  static const String cryptoUrl = _IrxEnv.cryptoUrl;

  @EnviedField(varName: 'CAS_URL')
  static const String casUrl = _IrxEnv.casUrl;

  @EnviedField(varName: 'AR_CAPTCHA_DOMAIN')
  static const String arCaptchaUrl = _IrxEnv.arCaptchaUrl;

  @EnviedField(varName: 'CLIENT_ID')
  static const String clientId = _IrxEnv.clientId;

  @EnviedField(varName: 'SECRET_KEY')
  static const String secretKey = _IrxEnv.secretKey;

  @EnviedField(varName: 'AR_CAPTCHA_SITE_KEY')
  static const String arCaptchaSiteKey = _IrxEnv.arCaptchaSiteKey;
}
