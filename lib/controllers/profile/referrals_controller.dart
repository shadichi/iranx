// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

// Project imports:
import '../../res/enum/status_types.dart';
import '../http/http_controller.dart';
import '../server_controller.dart';
import '/../global_configs.dart';
import '/../models/profile/referrals/monthly_referral.dart';
import '/../models/profile/referrals/referral_income.dart';
import '/../models/profile/referrals/referral_income_values.dart';
import '/../models/profile/referrals/referral_invited_user.dart';
import '/../res/common/pagination_helpers.dart';
import '/../res/common/universal_converter.dart';
import '/../res/key/all_controllers_key.dart';

class ReferralController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  //all variable
  String _apiMessage = nullString;

  static const _pageSize = defaultPaginationPageSize;

  late final PagingController<int, ReferralIncome>
  referralIncomesPagingController = createIntPagingController(
    pageSize: _pageSize,
    fetchPage: _getReferralIncomes,
  );

  late final PagingController<int, ReferralInvitedUser>
  referralInvitedUsersPagingController = createIntPagingController(
    pageSize: _pageSize,
    fetchPage: _getReferralSubUsers,
  );

  ReferralIncomeValues _totalReferralIncome = ReferralIncomeValues(
    settlement: 0,
    ableToDeposit: 0,
    waitingForSettlement: 0,
  );

  String _referralCode = nullString;

  final RxBool _isSettlementLoading = false.obs;

  final List<ReferralIncome> _referralIncomes = [];

  final List<MonthlyReferral> _monthlyReferrals = [];

  final List<ReferralInvitedUser> _referralSubUsers = [];

  //all getter
  String get apiMessage => _apiMessage;

  String get referralCode => _referralCode;

  RxBool get isSettlementLoading => _isSettlementLoading;

  List<ReferralIncome> get referralIncomes => _referralIncomes;

  List<MonthlyReferral> get monthlyReferrals => _monthlyReferrals;

  List<ReferralInvitedUser> get referralSubUsers => _referralSubUsers;

  ReferralIncomeValues get totalReferralIncome => _totalReferralIncome;

  //all setter

  //get monthly referral totalProfit and totalCount
  Future<bool> getMonthlyReferral() async {
    bool result = false;

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}referral/get-monthly-referral',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        _monthlyReferrals.clear();
        for (var income in response.data['data']) {
          _monthlyReferrals.add(MonthlyReferral.fromJson(income));
        }
        result = true;
      },
    );

    return result;
  }

  //withdraw ReferralIncome
  Future<bool> withdrawReferralIncome() async {
    bool result = false;

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}referralWalletSettlement/settlement',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        result = true;
      },
    );

    return result;
  }

  //get sum of all referrals
  Future<void> getReferralSum() async {
    //clear exiting data
    _totalReferralIncome = ReferralIncomeValues(
      ableToDeposit: 0,
      waitingForSettlement: 0,
      settlement: 0,
    );

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}referralWallet/sum/',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onSuccess: (response) {
        if (response.data['data'] is List) {
          if ((response.data['data'] as List).isNotEmpty) {
            double depositPrice = 0;
            double settlementPrice = 0;
            double waitForSettlePrice = 0;

            for (var item in response.data['data']) {
              if (item['status'] == StatusFlags.waiting_for_settlement.name) {
                waitForSettlePrice += DynamicConverter.toNumValue(
                  item['price'],
                );
              } else if (item['status'] == 'deposit') {
                //since we change 'deposit' in out status to 'not_settlement' for better understating, we do not use enum value here
                depositPrice += DynamicConverter.toNumValue(item['price']);
              } else if (item['status'] == StatusFlags.settlement.name) {
                settlementPrice += DynamicConverter.toNumValue(item['price']);
              }
            }
            //fill new ReferralIncomeValues
            _totalReferralIncome = ReferralIncomeValues(
              ableToDeposit: depositPrice,
              waitingForSettlement: waitForSettlePrice,
              settlement: settlementPrice,
            );
          }
        }
      },
    );
  }

  //get referrals incomes list
  Future<List<ReferralIncome>> _getReferralIncomes(int pageKey, _) async {
    final completer = Completer<List<ReferralIncome>>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}referralWallet?page=$pageKey',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        completer.completeError(error);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        completer.completeError(error);
      },
      onSuccess: (response) {
        final items = <ReferralIncome>[];

        for (var order in response.data['data']) {
          items.add(ReferralIncome.fromJson(order));
        }

        _referralIncomes
          ..clear()
          ..addAll(items);

        completer.complete(items);
      },
    );

    return completer.future;
  }

  Future<List<ReferralInvitedUser>> _getReferralSubUsers(int pageKey, _) async {
    final completer = Completer<List<ReferralInvitedUser>>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}referral/sub-users?page$pageKey',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        completer.completeError(error);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        completer.completeError(error);
      },
      onSuccess: (response) {
        final items = <ReferralInvitedUser>[];

        for (var user in response.data['data']) {
          items.add(ReferralInvitedUser.fromJson(user));
        }

        _referralSubUsers
          ..clear()
          ..addAll(items);

        completer.complete(items);
      },
    );

    return completer.future;
  }

  //invite friends
  Future<bool> getReferralCode() async {
    bool result = false;

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}referral/getcode',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result = false;
      },
      onSuccess: (response) {
        _referralCode = DynamicConverter.toStringValue(
          response.data['data']['referral_code'],
        );
        result = true;
      },
    );

    return result;
  }

  @override
  void onClose() {
    referralIncomesPagingController.dispose();
    referralInvitedUsersPagingController.dispose();
    super.onClose();
  }
}
