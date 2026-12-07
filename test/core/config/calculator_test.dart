import 'package:flutter_test/flutter_test.dart';

int calculateTotal(List<int> prices) {
  return prices.fold(0, (sum, price) => sum + price);
}

void main() {
  test('calculates total price correctly', () {
    final result = calculateTotal([100, 200, 300]);

    expect(result, 600);
  });
}
