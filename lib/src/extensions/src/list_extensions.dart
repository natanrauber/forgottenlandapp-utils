extension ListExtension on List<dynamic> {
  List<T> getSegment<T>({required int size, required int index}) {
    if (runtimeType != List<T>) {
      print('list.getSegment called with wrong type [$runtimeType, List<$T>]');
      return <T>[];
    }
    if (index < 0 || size <= 0) return <T>[];
    final int start = index * size;
    if (start >= length) return <T>[];
    int end = (index + 1) * size;
    if (end > length) end = length;
    return getRange(start, end).toList() as List<T>;
  }
}
