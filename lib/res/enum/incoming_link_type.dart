enum IncomingLinkType { deepLink, appLink, notification }

//convert string to incoming link type
IncomingLinkType convertStringToIncomingLinkType(String? type) {
  switch (type) {
    case 'deepLink':
      return IncomingLinkType.deepLink;
    case 'appLink':
      return IncomingLinkType.appLink;
    case 'notification':
      return IncomingLinkType.notification;
    default:
      return IncomingLinkType.deepLink;
  }
}
