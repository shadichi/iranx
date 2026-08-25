// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:get/get.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

// Project imports:
import '../models/update_bank_card_params.dart';
import '/../controllers/server_controller.dart';
import '/../global_configs.dart';
import '/../models/bank/bank.dart';
import '/../models/bank/bank_card.dart';
import '/../res/bank_infos.dart';
import '/../res/key/all_controllers_key.dart';
import 'http/http_controller.dart';

class BankController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  final RxBool _hasNoVerifiedCard = false.obs;

  String _apiMessage = nullString;

  String get apiMessage => _apiMessage;

  final RxList<BankCard> _bankCards = <BankCard>[].obs;

  RxList<BankCard> get bankCards => _bankCards;

  final RxInt _selectedBankCardIndex = (-1).obs;

  RxInt get selectedBankCardIndex => _selectedBankCardIndex;

  void setSelectedBankCardIndex(int value) =>
      _selectedBankCardIndex.value = value;

  BankCard? get selectedBankCard => _selectedBankCardIndex < 0
      ? null
      : _bankCards[_selectedBankCardIndex.value];

  final RxBool _isChangingDefaultBankCard = false.obs;

  RxBool get hasNoVerifiedCard => _hasNoVerifiedCard;

  RxBool get isChangingDefaultBankCard => _isChangingDefaultBankCard;

  set setHasNoVerifiedCard(bool value) => _hasNoVerifiedCard.value = value;

  Bank getBankInfo(String cardNumber) {
    return banks.firstWhere(
      (element) =>
          element.code ==
          cardNumber.characters.take(6).toString().toEnglishDigit(),
      orElse: () {
        return defaultBank;
      },
    );
  }

  Future<String?> getShebaNumber(String cardNumber) async {
    String? result;

    await ApiService.instance.request(
      method: HttpMethod.post,
      url: '${serverController.server.serverAddress}inquiry-card-number-bank',
      headers: HttpController().getHeader(),
      data: HttpController().setBody(
        body: {'card_number': cardNumber.toEnglishDigit()},
      ),
      onSuccess: (response) {
        result = response.data['data']['shaba_number'].toString();
        //remove all non-digit characters
        result = result?.replaceAll(RegExp(r"\D"), "");
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
    );

    return result;
  }

  Future<String?> updateBankCard({required UpdateBankCardParams params}) async {
    String? result;

    await ApiService.instance.request(
      method: HttpMethod.put,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}verification-doc/${params.cardId}',
      data: {
        'card_number': params.cardNumber.toEnglishDigit(),
        'shaba_number': params.shebaNumber.toEnglishDigit(),
        'bank_name': params.bankName,
        'type': 'bank_card_image',
      },
      onSuccess: (response) {
        result = response.data['message'];
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
    );

    return result;
  }

  Future<String?> addBankCard(
    String bankName,
    String cardNumber,
    String shebaNumber,
  ) async {
    String? result;

    await ApiService.instance.request(
      method: HttpMethod.post,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}verification-doc/bank-card',
      data: {
        'card_number': cardNumber.toEnglishDigit(),
        'shaba_number': shebaNumber.toEnglishDigit(),
        'bank_name': bankName,
      },
      onSuccess: (response) {
        result = response.data['message'];
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
    );

    return result;
  }

  Future<bool> setCardAsDefault(String cardId) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.put,
      headers: HttpController().getHeader(),
      url:
          '${serverController.server.serverAddress}verification-doc/$cardId/set-default-bank-card',
      onSuccess: (response) {
        _apiMessage = response.data['message'];
        result.complete(true);
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
    );

    return result.future;
  }

  Future<List<BankCard>?> getBankCards() async {
    List<BankCard>? bankCards;

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}verification-doc/bank-card',
      onSuccess: (response) {
        bankCards = [];
        for (var card in response.data['data']) {
          bankCards?.add(BankCard.fromJson(card));
        }
        _bankCards.value = bankCards!;
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
    );

    return bankCards;
  }
}
