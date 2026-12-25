enum NetworkStatus {
  init,
  loading,
  loadingMore,
  success,
  failed,
  loadMoreFailed,
}

extension RS on NetworkStatus {
  bool get isInit => this == .init;

  bool get isLoading => this == .loading;

  bool get isLoadingMore => this == .loadingMore;

  bool get isSuccess => this == .success;

  bool get isFailed => this == .failed;

  bool get isLoadMoreFailed => this == .loadMoreFailed;
}
