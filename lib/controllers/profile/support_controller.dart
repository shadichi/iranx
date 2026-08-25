// Dart imports:
import 'dart:async';

// Package imports:
import 'package:api_sentinel/api_sentinel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart' as chattypes;
import 'package:get/get.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

// Project imports:
import '../../models/support/department.dart';
import '../../models/support/ticket.dart';
import '../../models/support/ticket_order.dart';
import '../../models/uploaded_image.dart';
import '../../res/common/pagination_helpers.dart';
import '../../res/enum/status_types.dart';
import '../../res/enum/support/message_score.dart';
import '../http/http_controller.dart';
import '../utils/custom_stream_controller.dart';
import '/../controllers/authentication/auth_controller.dart';
import '/../controllers/server_controller.dart';
import '/../controllers/utils/text_controller.dart';
import '/../global_configs.dart';
import '/../res/crypto_module.dart';
import '/../res/enum/order_type.dart';
import '/../res/key/all_controllers_key.dart';

class SupportController extends GetxController {
  ServerController serverController = Get.find(
    tag: AllControllersKey.serverControllerKey,
  );

  AuthController authController = Get.find(
    tag: AllControllersKey.authControllerKey,
  );

  //all variable
  String _apiMessage = nullString;

  Ticket? _ticket;

  List<Ticket> _tickets = [];

  Department? _department;

  List<TicketOrder> _ticketOrders = [];

  String _initialMessage = nullString;

  final String _cryptoDepartmentId = '60affd86b04e951f303e4376';

  final RxInt _unreadTicketCount = 0.obs;

  final RxInt _selectedOrderIndex = (-1).obs;

  final RxInt _selectedSubjectIndex = (-1).obs;

  final RxString _newTicketSubject = nullString.obs;

  CustomStreamController<bool>? _refreshTicketListStream;

  Rx<List<PlatformFile>> _pickedFiles = Rx<List<PlatformFile>>([]);

  static const _pageSize = defaultPaginationPageSize;

  late final PagingController<int, Ticket> ticketsPagingController =
      createIntPagingController(pageSize: _pageSize, fetchPage: getTickets);

  //all getter
  CustomStreamController<bool>? get refreshTicketList =>
      _refreshTicketListStream;

  Ticket? get ticket => _ticket;

  List<Ticket> get tickets => _tickets;

  String get apiMessage => _apiMessage;

  Department? get department => _department;

  String get initialMessage => _initialMessage;

  RxInt get unreadTicketCount => _unreadTicketCount;

  String get cryptoDepartmentId => _cryptoDepartmentId;

  RxString get newTicketSubject => _newTicketSubject;

  List<TicketOrder> get ticketOrders => _ticketOrders;

  RxInt get selectedOrderIndex => _selectedOrderIndex;

  RxInt get selectedSubjectIndex => _selectedSubjectIndex;

  Rx<List<PlatformFile>> get pickedFiles => _pickedFiles;

  //all setter
  set setRefreshTicketList(bool value) =>
      _refreshTicketListStream?.addValue(value);

  set setInitialMessage(String value) => _initialMessage = value;

  //all void
  void setRefreshTicketStream() {
    _refreshTicketListStream = CustomStreamController<bool>();
  }

  //chat message related vars
  final Uuid _uuid = const Uuid();

  final chattypes.InMemoryChatController chatController =
      chattypes.InMemoryChatController();

  //the user who is chatting with the support
  final chattypes.User _user = const chattypes.User(id: 'userId1');

  //the supporter who sending messages to the user
  final chattypes.User _sender = const chattypes.User(id: 'userId2');

  Uuid get uuid => _uuid;

  chattypes.User get user => _user;

  chattypes.User get sender => _sender;

  List<chattypes.Message> get messages => chatController.messages;

  Future<chattypes.User?> resolveUser(String id) async {
    if (id == _user.id) return _user;
    if (id == _sender.id) return _sender;
    return null;
  }

  void addNewMessage(chattypes.Message message) {
    chatController.insertMessage(message);
  }

  Future<void> removeLastMessage() async {
    final currentMessages = chatController.messages;
    if (currentMessages.isNotEmpty) {
      await chatController.removeMessage(currentMessages.last);
    }
  }

  void resetMessage() {
    _pickedFiles = Rx<List<PlatformFile>>([]);
    chatController.setMessages([], animated: false);
  }

  @override
  void onClose() {
    chatController.dispose();
    ticketsPagingController.dispose();
    super.onClose();
  }

  void resetUnreadMessageCount() {
    _unreadTicketCount.value = 0;
  }

  Future<List<Ticket>> getTickets(int pageKey, _) async {
    final completer = Completer<List<Ticket>>();
    String url =
        '${serverController.server.serverAddress}ticket?page=$pageKey&department_id=$_cryptoDepartmentId';

    await ApiService.instance.request(
      url: url,
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
      },
      onSuccess: (response) {
        final tickets = (response.data['data'] as List)
            .map((department) => Ticket.fromJson(department))
            .toList();
        _tickets = tickets;

        if (pageKey == 1) {
          _unreadTicketCount.value = calculateUnReadTicketCount();
        }

        completer.complete(tickets);
      },
    );

    return completer.future;
  }

  //new ticket requests
  Future<bool> getDepartments() async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}departments',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        //get all departments
        List<Department> departments = (response.data['data'] as List)
            .map((department) => Department.fromJson(department))
            .toList();

        //get crypto departments
        _department = departments.firstWhereOrNull(
          (item) => item.id == _cryptoDepartmentId,
        );

        if (_department == null) return result.complete(false);

        result.complete(true);
      },
    );
    return result.future;
  }

  String getTicketOrderDisplayText(int index) {
    final TicketOrder order = _ticketOrders[index];
    final String label = order.orderType == OrderType.sellToIranicard
        ? 'sell_to_iran_exchange'.trParams({'currency': order.title})
        : 'buy_from_iran_exchange'.trParams({'currency': order.title});

    return TextsController().convertDigitsByLocale(
      '${order.displayId} - $label',
    );
  }

  Future<bool> getTicketOrders() async {
    final result = Completer<bool>();
    _ticketOrders.clear();

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}all-orders',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        _ticketOrders = (response.data['data'] as List)
            .map((ticketOrder) => TicketOrder.fromJson(ticketOrder))
            .where((item) => item.moduleSlug == CryptoModule.crypto.slug)
            .toList();

        result.complete(true);
      },
    );

    return result.future;
  }

  Future<bool> getTicketDetailsById(String id) async {
    final result = Completer<bool>();

    _ticket = null;

    await ApiService.instance.request(
      method: HttpMethod.get,
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}ticket/$id',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        _ticket = Ticket.fromJson(response.data['data']);
        result.complete(true);
      },
    );

    return result.future;
  }

  Future<bool> submitAnswerInTicket(
    String id,
    String text,
    List<UploadedImage> uploadedImageList,
  ) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.post,
      data: {
        'content': text,
        'media_ids': uploadedImageList.isNotEmpty
            ? uploadedImageList.map((e) => e.id).toList()
            : [],
      },
      headers: HttpController().getHeader(),
      url: '${serverController.server.serverAddress}ticket/$id/answer',
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        //notify ticket list refresh
        _refreshTicketListStream?.addValue(true);
        result.complete(true);
      },
    );

    return result.future;
  }

  Future<bool> closeTicket(String id) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.put,
      url: '${serverController.server.serverAddress}ticket/$id/close',
      headers: HttpController().getHeader(),
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        //notify ticket list refresh
        _refreshTicketListStream?.addValue(true);
        result.complete(true);
      },
    );

    return result.future;
  }

  Future<bool> submitNewTicket(
    String content,
    List<UploadedImage> uploadedImageList,
  ) async {
    final result = Completer<bool>();

    _ticket = null;

    if (_department == null) {
      _apiMessage = 'department_not_found'.tr;
      result.complete(false);
      return result.future;
    }

    await ApiService.instance.request(
      method: HttpMethod.post,
      url: '${serverController.server.serverAddress}ticket',
      headers: HttpController().getHeader(),
      data: {
        'content': content,
        'department_id': department!.id,
        'media_ids': uploadedImageList.isNotEmpty
            ? uploadedImageList.map((e) => e.id).toList()
            : [],
        if (department!.subjects.isEmpty) 'subject': newTicketSubject.value,
        if (department!.subjects.isNotEmpty)
          'subject_id': department!.subjects[_selectedSubjectIndex.value].id,
        if (selectedOrderIndex.value != -1)
          'order_id': _ticketOrders[_selectedOrderIndex.value].id,
      },
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        _ticket = Ticket.fromJson(response.data['data']);
        _refreshTicketListStream?.addValue(true);
        result.complete(true);
      },
    );

    return result.future;
  }

  //submit score for one specific message
  Future<bool> submitScore(String messageId, MessageScore score) async {
    final result = Completer<bool>();

    await ApiService.instance.request(
      method: HttpMethod.post,
      url: '${serverController.server.serverAddress}ticket/$messageId/score',
      headers: HttpController().getHeader(),
      data: {'score': score.name.toString()},
      onCatchDioException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onCatchException: (error) {
        _apiMessage = handleErrorMessage(error, key: errorMessageKey);
        result.complete(false);
      },
      onSuccess: (response) {
        result.complete(true);
      },
    );

    return result.future;
  }

  int calculateUnReadTicketCount() {
    int count = 0;
    for (Ticket ticket in _tickets) {
      if (ticket.status.status == StatusFlags.not_seen) {
        count++;
      }
    }
    return count;
  }

  String getGoftinoUrl() {
    String goftinoUrl = authController.isAuth
        ? '${serverController.server.goftinoUrl}&phone=${authController.user.mobile}&name=${authController.user.firstName} ${authController.user.lastName}'
        : serverController.server.goftinoUrl;

    return goftinoUrl;
  }

  void launchNumber(String number) async {
    var uri = Uri(scheme: 'tel', path: number);
    var canLaunch = await canLaunchUrl(uri);
    if (canLaunch) {
      launchUrl(uri);
    }
  }
}
