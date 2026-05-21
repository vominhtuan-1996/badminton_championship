class LoadMoreModel<T> {
  final List<T> items;
  final int total;

  LoadMoreModel({
    required this.items,
    required this.total,
  });
}
