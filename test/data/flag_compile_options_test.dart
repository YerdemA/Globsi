import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_graphics/vector_graphics.dart';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart';

/// Flags are compiled with half-precision control points and without the
/// overdraw optimizer (pubspec.yaml), which roughly halves their size. This
/// checks that every flag still looks the same as with the default options
/// at the largest size the app shows (flashcards, ~780 px wide).
void main() {
  test('pubspec compiles flags with these options', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('--no-optimize-overdraw'));
    expect(pubspec, contains('--use-half-precision-control-points'));
  });

  testWidgets('compact flag encoding looks like the default one', (
    tester,
  ) async {
    const width = 800;
    const height = 600;
    // The masking and clipping optimizers need the native path library.
    expect(initializePathOpsFromFlutterCache(), isTrue);
    final failures = <String>[];
    var worst = (name: '', share: 0.0);
    await tester.runAsync(() async {
      final files =
          Directory('assets/flags').listSync().whereType<File>().toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      for (final file in files) {
        final xml = file.readAsStringSync();
        final name = file.uri.pathSegments.last;
        Future<Uint8List> render({required bool compact}) async {
          final bytes = encodeSvg(
            xml: xml,
            debugName: name,
            // The overdraw optimizer is off in both: it makes files larger
            // and draws some flags wrongly (black patches on Serbia's eagle).
            enableOverdrawOptimizer: false,
            useHalfPrecisionControlPoints: compact,
          );
          final info = await vg.loadPicture(_Bytes(bytes), null);
          final recorder = ui.PictureRecorder();
          ui.Canvas(recorder)
            ..scale(width / info.size.width, height / info.size.height)
            ..drawPicture(info.picture);
          final image = await recorder.endRecording().toImage(width, height);
          final data = await image.toByteData();
          info.picture.dispose();
          image.dispose();
          return data!.buffer.asUint8List();
        }

        final reference = await render(compact: false);
        final compact = await render(compact: true);
        // Compared in 4×4 blocks (as seen from a little further away):
        // sub-pixel edge moves from rounded control points average out,
        // changed or missing shapes do not.
        const block = 4;
        var differing = 0;
        for (var by = 0; by < height; by += block) {
          for (var bx = 0; bx < width; bx += block) {
            for (var c = 0; c < 4; c++) {
              var sum = 0;
              for (var y = by; y < by + block; y++) {
                for (var x = bx; x < bx + block; x++) {
                  final i = (y * width + x) * 4 + c;
                  sum += reference[i] - compact[i];
                }
              }
              if ((sum / (block * block)).abs() > 24) {
                differing++;
                break;
              }
            }
          }
        }
        final share = differing / (width * height / (block * block));
        if (share > worst.share) worst = (name: name, share: share);
        if (share > 0.001) {
          failures.add('$name ${(share * 100).toStringAsFixed(2)} %');
        }
      }
    });
    expect(
      failures,
      isEmpty,
      reason: 'largest: ${worst.name} ${worst.share * 100} %',
    );
  });
}

class _Bytes extends BytesLoader {
  const new(this.bytes);

  final Uint8List bytes;

  @override
  Future<ByteData> loadBytes(BuildContext? context) =>
      Future.syncValue(ByteData.sublistView(bytes));
}
