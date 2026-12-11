import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:text_pagination/text_pagination.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Pagination', () {
    test('handles empty text and non-positive page dimensions', () {
      expect(
        Pagination.setPage('', 500, 300, 'Roboto', 20.0, 1.0, 1.5),
        isTrue,
      );
      expect(Pagination.pageLength(), 0);
      expect(Pagination.pageText(0), '');

      expect(
        Pagination.setPage('Hello world', 0, 300, 'Roboto', 20.0, 1.0, 1.5),
        isTrue,
      );
      expect(Pagination.pageLength(), 0);
      expect(Pagination.pageText(0), '');

      expect(
        Pagination.setPage('Hello world', 500, -10, 'Roboto', 20.0, 1.0, 1.5),
        isTrue,
      );
      expect(Pagination.pageLength(), 0);
      expect(Pagination.pageText(0), '');
    });

    test('paginates mixed Korean and ASCII text without losing characters', () {
      final String source = List<String>.generate(
        40,
        (int index) => '문장 $index: Flutter text pagination test! ',
      ).join();

      final bool done = Pagination.setPage(
        source,
        240,
        220,
        'Roboto',
        20.0,
        1.0,
        1.4,
        textScaler: TextScaler.noScaling,
      );

      expect(done, isTrue);
      expect(Pagination.pageLength(), greaterThan(1));

      final StringBuffer reassembled = StringBuffer();
      for (int i = 0; i < Pagination.pageLength(); i++) {
        reassembled.write(Pagination.pageText(i));
      }
      expect(reassembled.toString(), source);
      expect(Pagination.pageText(-1), '');
      expect(Pagination.pageText(Pagination.pageLength()), '');
    });

    test('handles explicit newlines across pages', () {
      final String source =
          List<String>.generate(30, (int i) => 'Line $i').join('\n');

      Pagination.setPage(
        source,
        150,
        250,
        'Roboto',
        20.0,
        1.0,
        1.5,
        textScaler: TextScaler.noScaling,
      );

      expect(Pagination.pageLength(), greaterThan(1));
      final String combined = List<String>.generate(
        Pagination.pageLength(),
        Pagination.pageText,
      ).join();
      expect(combined, source);
    });

    test('recalculates pages on setStyle and respects TextScaler', () {
      final String source = List<String>.filled(
        60,
        '가나다라마바사 ABCDEFG 12345. ',
      ).join();

      Pagination.setPage(
        source,
        300,
        240,
        'Roboto',
        16.0,
        1.0,
        1.4,
        textScaler: TextScaler.noScaling,
      );
      final int smallFontPages = Pagination.pageLength();

      Pagination.setStyle('Roboto', 32.0, 1.0, 1.4);
      final int largeFontPages = Pagination.pageLength();
      expect(largeFontPages, greaterThanOrEqualTo(smallFontPages));

      Pagination.setPage(
        source,
        300,
        240,
        'Roboto',
        18.0,
        1.0,
        1.4,
        textScaler: TextScaler.noScaling,
      );
      final int normalScalePages = Pagination.pageLength();

      Pagination.setStyle(
        'Roboto',
        18.0,
        1.0,
        1.4,
        textScaler: const TextScaler.linear(2.0),
      );
      final int doubleScalePages = Pagination.pageLength();
      expect(doubleScalePages, greaterThanOrEqualTo(normalScalePages));
    });

    test('safely paginates when page dimensions are smaller than one glyph', () {
      const String source = '짧은 테스트 문자열';
      Pagination.setPage(
        source,
        10,
        10,
        'Roboto',
        40.0,
        2.0,
        1.5,
        textScaler: TextScaler.noScaling,
      );

      expect(Pagination.pageLength(), greaterThan(0));
      final String combined = List<String>.generate(
        Pagination.pageLength(),
        Pagination.pageText,
      ).join();
      expect(combined, source);
    });
  });
}
