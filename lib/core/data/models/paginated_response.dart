class PaginatedResponseModel<T> {
  PaginatedResponseModel({
    required this.data,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.last,
    required this.numberOfElements,
  });

  final List<T> data;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool last;
  final int numberOfElements;

  int get nextPage => (pageNumber + 1);
}
