class PageRequest {
  const PageRequest({this.page = 0, this.pageSize = defaultPageSize})
    : assert(page >= 0),
      assert(pageSize > 0);

  static const defaultPageSize = 20;
  static const maxPageSize = 100;

  final int page;
  final int pageSize;

  int get from => page * effectivePageSize;
  int get to => from + effectivePageSize - 1;

  int get effectivePageSize {
    return pageSize > maxPageSize ? maxPageSize : pageSize;
  }
}
