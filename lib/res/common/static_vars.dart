// Project imports:
import '../env/irx_env_helper.dart';
import '../env/irx_env_key.dart';

class ReferralUrls {
  static String registerUrl =
      IrxEnvHelper.get(IrxEnvKey.referralCodeRegisterUrl) ?? '';
}

class SurveyUrls {
  static String surveyUrl = IrxEnvHelper.get(IrxEnvKey.surveyUrl) ?? '';
}

String supportPhoneNumber = '09614';
