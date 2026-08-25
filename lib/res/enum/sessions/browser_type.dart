enum BrowserType { CHROME, FIREFOX, SAFARI, EDGE, OPERA, UNKNOWN }

BrowserType convertStringToBrowserType(String? type) {
  switch (type) {
    case 'chrome':
      return BrowserType.CHROME;
    case 'opera':
      return BrowserType.OPERA;
    case 'firefox':
      return BrowserType.FIREFOX;
    case 'safari':
      return BrowserType.SAFARI;
    case 'edge':
      return BrowserType.EDGE;
    default:
      return BrowserType.UNKNOWN;
  }
}
