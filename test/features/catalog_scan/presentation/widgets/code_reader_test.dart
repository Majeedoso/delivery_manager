import 'package:delivery_manager/features/catalog_scan/presentation/widgets/code_reader.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

/// Which barcode counts among all the camera reads (the owner's plan,
/// 2027-01-02): one misread must not, the product still in front of the camera
/// must not count twice, and the next one must count at once.
void main() {
  const cola = '6134318001610';
  const semolina = '6130012345678';

  /// The camera reads a picture four times a second. What each one gives.
  List<String?> reads(
    FakeAsync time,
    CodeReader reader,
    List<List<String>> pictures,
  ) => [
    for (final picture in pictures)
      () {
        time.elapse(const Duration(milliseconds: 250));
        return reader.read(picture);
      }(),
  ];

  void play(void Function(FakeAsync time, CodeReader reader) body) =>
      fakeAsync((time) => body(time, CodeReader()));

  test('a barcode counts once it is read twice the same', () {
    play((time, reader) {
      expect(reads(time, reader, [[cola], [cola]]), [null, cola]);
    });
  });

  test('one misread in between starts again', () {
    play((time, reader) {
      expect(
        reads(time, reader, [[cola], [semolina], [cola], [cola]]),
        [null, null, null, cola],
      );
    });
  });

  test('the product still in front of the camera does not count again', () {
    play((time, reader) {
      expect(
        reads(time, reader, List.filled(40, [cola])).nonNulls,
        [cola],
      );
    });
  });

  test('it counts again once it was away for three seconds', () {
    play((time, reader) {
      reads(time, reader, [[cola], [cola]]);
      time.elapse(const Duration(seconds: 2));
      expect(reads(time, reader, [[cola], [cola]]).nonNulls, isEmpty);

      time.elapse(const Duration(seconds: 3));
      expect(reads(time, reader, [[cola], [cola]]).nonNulls, [cola]);
    });
  });

  test('the next product counts at once, and the first again after it', () {
    play((time, reader) {
      expect(
        reads(time, reader, [
          [cola],
          [cola],
          [semolina],
          [semolina],
          [cola],
          [cola],
        ]),
        [null, cola, null, semolina, null, cola],
      );
    });
  });

  test('two side by side count once each, the nearest to the centre first', () {
    play((time, reader) {
      expect(
        reads(time, reader, List.filled(20, [semolina, cola])).nonNulls,
        [semolina, cola],
      );
    });
  });

  test('the one just answered for does not count again when the camera '
      'is back, a minute later', () {
    play((time, reader) {
      reads(time, reader, [[cola], [cola]]);
      time.elapse(const Duration(minutes: 1));

      reader.resume();
      expect(
        reads(time, reader, List.filled(20, [cola])).nonNulls,
        isEmpty,
      );
      expect(reads(time, reader, [[semolina], [semolina]]).last, semolina);
    });
  });
}
