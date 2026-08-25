enum ClientType { APP, WEB, PWA, UNKNOWN }

ClientType convertStringToClientType(String? type) {
  switch (type) {
    case 'web':
      return ClientType.WEB;
    case 'app':
      return ClientType.APP;
    case 'pwa':
      return ClientType.PWA;
    default:
      return ClientType.UNKNOWN;
  }
}
