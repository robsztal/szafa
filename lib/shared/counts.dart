String itemCount(int count) => count == 1 ? '1 rzecz' : '$count rzeczy';

String lookCount(int count) {
  if (count == 1) return '1 look';
  final few =
      count % 10 >= 2 &&
      count % 10 <= 4 &&
      (count % 100 < 12 || count % 100 > 14);
  return few ? '$count looki' : '$count looków';
}
