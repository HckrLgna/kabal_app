import 'package:flutter_test/flutter_test.dart';
import 'package:kabal/utils/greeting.dart';

void main() {
  test('greeting follows local morning, afternoon, and evening hours', () {
    expect(greetingForTime(DateTime(2026, 1, 1, 4)), '¡Buenas noches!');
    expect(greetingForTime(DateTime(2026, 1, 1, 5)), '¡Buenos días!');
    expect(greetingForTime(DateTime(2026, 1, 1, 12)), '¡Buenas tardes!');
    expect(greetingForTime(DateTime(2026, 1, 1, 19)), '¡Buenas noches!');
  });
}
