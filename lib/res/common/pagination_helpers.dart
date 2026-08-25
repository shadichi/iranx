// Package imports:
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

const int defaultPaginationPageSize = 10;

/// Decides the next page key from already-committed state.
/// End-of-list is inferred from the last page size so we never mutate
/// [PagingController.value] mid-fetch (which races with [PagingController.refresh]).
int? intGetNextPageKey<T>(
  PagingState<int, T> state, {
  int pageSize = defaultPaginationPageSize,
  bool isSinglePage = false,
}) {
  if (isSinglePage && (state.keys?.isNotEmpty ?? false)) {
    return null;
  }

  final lastPage = state.pages?.lastOrNull;
  if (lastPage != null && lastPage.length < pageSize) {
    return null;
  }

  if (!state.hasNextPage) {
    return null;
  }

  return state.nextIntPageKey;
}

PagingController<int, T> createIntPagingController<T>({
  required Future<List<T>> Function(
    int pageKey,
    PagingController<int, T> controller,
  )
  fetchPage,
  int pageSize = defaultPaginationPageSize,
  bool isSinglePage = false,
}) {
  late final PagingController<int, T> controller;
  controller = PagingController<int, T>(
    getNextPageKey: (state) => intGetNextPageKey(
      state,
      pageSize: pageSize,
      isSinglePage: isSinglePage,
    ),
    fetchPage: (pageKey) => fetchPage(pageKey, controller),
  );
  return controller;
}
