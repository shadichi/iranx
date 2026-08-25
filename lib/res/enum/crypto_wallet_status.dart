enum CryptoWalletStatus {
  INIT,
  PENDING,
  FIRST_COMMIT,
  CANCEL,
  COMMIT,
  AWAITING_USER_VALIDATE,
  FAIL,
  SUCCESS,
}

CryptoWalletStatus? convertStringToCryptoWalletStatus(String status) {
  switch (status.toUpperCase()) {
    case 'INIT':
      return CryptoWalletStatus.INIT;
    case 'PENDING':
      return CryptoWalletStatus.PENDING;
    case 'FIRST_COMMIT':
      return CryptoWalletStatus.FIRST_COMMIT;
    case 'CANCEL':
      return CryptoWalletStatus.CANCEL;
    case 'COMMIT':
      return CryptoWalletStatus.COMMIT;
    case 'AWAITING_USER_VALIDATE':
      return CryptoWalletStatus.AWAITING_USER_VALIDATE;
    case 'FAIL':
      return CryptoWalletStatus.FAIL;
    case 'SUCCESS':
      return CryptoWalletStatus.SUCCESS;
  }
  return null;
}
