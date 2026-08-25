/// Enum of all environment variable keys for IranExchange project.
/// ⚠️ IMPORTANT: This file contains only non-secure variables.
enum IrxEnvKey {
  // Server Type
  serverType('SERVER_TYPE'),

  // Base URL
  baseUrl('BASE_URL'),

  // Wallet Server Addresses
  walletUrl('WALLET_URL'),

  // Shared Storage Server Addresses
  sharedStorageUrl('SHARED_STORAGE_URL'),

  // Goftino
  goftinoUrl('GOFTINO_URL'),

  // Static URL
  referralCodeRegisterUrl('REFERRAL_CODE_REGISTER_URL'),

  // Survey URL
  surveyUrl('SURVEY'),

  // Strapi URL
  strapiUrl('STRAPI_URL'),

  // Crypto Server Addresses
  cryptoUrl('CRYPTO_URL'),

  // CAS Server
  casUrl('CAS_URL'),

  // ArCaptcha Domain
  arCaptchaUrl('AR_CAPTCHA_DOMAIN'),

  // Client ID
  clientId('CLIENT_ID'),

  // Secret key
  secretKey('SECRET_KEY'),

  // ar captcha site key
  arCaptchaSiteKey('AR_CAPTCHA_SITE_KEY'),

  // Web Push Notification VAPID Key
  webPushNotificationVapidKey('WEB_PUSH_NOTIFICATION_VAPID_KEY');

  final String key;

  const IrxEnvKey(this.key);
}
