import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/profile/domain/portrait_image.dart';

void main() {
  test('a real picture becomes a png small enough to store', () async {
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
    );
    final fitted = await fitPortrait(png);
    expect(fitted, isNotNull);
    expect(fitted!.length, lessThanOrEqualTo(maxPortraitBytes));
    expect(fitted, isNotEmpty);
  });

  test('bytes that are not a picture fail instead of being stored', () async {
    expect(await fitPortrait(Uint8List(0)), isNull);
    expect(await fitPortrait(Uint8List.fromList(const [1, 2, 3, 4])), isNull);
    expect(await fitPortrait(Uint8List(8 * 1024 * 1024 + 1)), isNull);
  });
}
