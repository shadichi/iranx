// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'deferred_loader_helper.dart';

import '/../screens/support/tickets_list_screen.dart'
    deferred as tickets_list_screen;

import '/../screens/support/new_ticket_screen.dart'
    deferred as new_ticket_screen;

import '/../screens/support/ticket_details_screen.dart'
    deferred as ticket_details_screen;

class SupportDeferredHelper {
  final ticketListScreen = DeferredLoader(
    () => tickets_list_screen.loadLibrary(),
    () =>
        ({String? source}) => tickets_list_screen.TicketsListScreen(),
  );

  final newTicketScreen = DeferredLoader(
    () => new_ticket_screen.loadLibrary(),
    () =>
        ({String? source}) => new_ticket_screen.NewTicketScreen(source: source),
  );

  final ticketDetailsScreen = DeferredLoader<TicketDetailScreenFactory>(
    () => ticket_details_screen.loadLibrary(),
    () =>
        ({String? source, required String ticketId}) =>
            ticket_details_screen.TicketDetailsScreen(
              ticketId: ticketId,
              source: source,
            ),
  );
}

typedef TicketDetailScreenFactory =
    Widget Function({String? source, required String ticketId});

typedef NewTicketScreenFactory = Widget Function({String? source});

typedef TicketListScreenFactory = Widget Function({String? source});
