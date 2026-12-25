extension PagingListExtension<T> on List<List<T>> {
  List<List<T>> _copyPages() {
    return map((page) => List<T>.from(page)).toList();
  }

  List<List<T>> removeById<ID>({
    required ID itemId,
    required ID Function(T item) idOf,
  }) {
    final updatedPages = _copyPages();

    for (final page in updatedPages) {
      page.removeWhere((item) => idOf(item) == itemId);
    }

    return updatedPages;
  }

  List<List<T>> addToBeginning<ID>({
    required T item,
    required ID Function(T item) idOf,
  }) {
    final updatedPages = _copyPages();
    final newItemId = idOf(item);

    for (final page in updatedPages) {
      page.removeWhere((existingItem) => idOf(existingItem) == newItemId);
    }

    if (updatedPages.isEmpty) {
      updatedPages.add(<T>[item]);
    } else {
      updatedPages.first.insert(0, item);
    }

    return updatedPages;
  }

  List<List<T>>? replaceById<ID>({
    required T updatedItem,
    required ID Function(T item) idOf,
    int? fallbackIndex,
  }) {
    final updatedPages = _copyPages();
    final updatedItemId = idOf(updatedItem);

    for (final page in updatedPages) {
      final index = page.indexWhere((item) => idOf(item) == updatedItemId);

      if (index != -1) {
        page[index] = updatedItem;
        return updatedPages;
      }
    }

    if (fallbackIndex == null || fallbackIndex < 0) {
      return null;
    }

    var remainingIndex = fallbackIndex;

    for (final page in updatedPages) {
      if (remainingIndex < page.length) {
        page[remainingIndex] = updatedItem;
        return updatedPages;
      }

      remainingIndex -= page.length;
    }

    return null;
  }
}
