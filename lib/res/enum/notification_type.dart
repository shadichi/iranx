enum NotificationType {
  authorization,
  order,
  poll,
  support,
  increase_crypto,
  decrease_crypto,
  ads,
  inform,
}

NotificationType getNotificationTypeFromString(String? type) {
  switch (type) {
    case 'authorization':
      return NotificationType.authorization;
    case 'order':
      return NotificationType.order;
    case 'poll':
      return NotificationType.poll;
    case 'support':
      return NotificationType.support;
    case 'increase_crypto':
      return NotificationType.increase_crypto;
    case 'decrease_crypto':
      return NotificationType.decrease_crypto;
    case 'ads':
      return NotificationType.ads;
    case 'inform':
      return NotificationType.inform;
    default:
      return NotificationType.inform;
  }
}
