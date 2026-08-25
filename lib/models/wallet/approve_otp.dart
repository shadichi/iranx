//use for `sendOtpApproveTransaction` api data in defaultPurchaseController

// Package imports:
import 'package:persian_number_utility/persian_number_utility.dart';

class ApproveOtp {
  final String trackingId;
  final String walletAddress;
  final String verificationCode;

  ApproveOtp({
    required this.trackingId,
    required this.walletAddress,
    required this.verificationCode,
  });

  Map<String, dynamic> toJson() => {
    'tracking_id': trackingId,
    'wallet_address': walletAddress,
    'verification_code': verificationCode.toEnglishDigit(),
  };
}
