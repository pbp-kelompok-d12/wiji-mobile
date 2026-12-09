import 'package:flutter_test/flutter_test.dart';
import 'package:wiji_mobile/core/utils/angka.dart';

void main() {
  test('nol di belakang koma dari server dibuang', () {
    expect(angkaRapi('380.000000'), '380');
    expect(angkaRapi('5.000000'), '5');
  });

  test('desimal pakai koma', () {
    expect(angkaRapi('0.250000'), '0,25');
    expect(angkaRapi(14.5), '14,5');
    expect(angkaRapi(31.0), '31');
  });

  test('angka bulat sama nol tetap utuh', () {
    expect(angkaRapi('100'), '100');
    expect(angkaRapi(0), '0');
    expect(angkaRapi('0.000000'), '0');
  });
}
