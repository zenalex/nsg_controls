import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nsg_controls/file_picker/nsg_upload_file.dart';

class _LargeFile extends XFile {
  _LargeFile() : super('match.mp4');

  static const total = 144673314;

  @override
  Future<int> length() async => total;

  @override
  Future<Uint8List> readAsBytes() async {
    throw StateError('The upload must not read the entire file');
  }

  @override
  Stream<Uint8List> openRead([int? start, int? end]) async* {
    final count = end! - start!;
    expect(count, inInclusiveRange(1, 8 * 1024 * 1024));
    yield Uint8List(count)..[0] = start ~/ (8 * 1024 * 1024);
  }
}

void main() {
  test('uploads 145 MB in bounded parts with acknowledged progress', () async {
    final upload = await NsgUploadFile.fromFile(_LargeFile());
    var acknowledged = 0;
    var parts = 0;
    await upload.uploadParts(
      sendPart: (offset, bytes) async {
        expect(offset, acknowledged);
        expect(bytes.first, parts);
        acknowledged += bytes.length;
        parts++;
      },
      onProgress: (sent, total) {
        expect(sent, acknowledged);
        expect(total, _LargeFile.total);
      },
    );
    expect(acknowledged, _LargeFile.total);
    expect(parts, 18);
  }, testOn: 'vm');

  test(
    'stops at a failed part and can resume at the last acknowledgement',
    () async {
      final upload = await NsgUploadFile.fromFile(
        XFile.fromData(Uint8List.fromList(List.generate(10, (index) => index))),
      );
      final progress = <int>[];
      Future<void> failedTransfer() => upload.uploadParts(
        partSize: 4,
        sendPart: (offset, bytes) async {
          if (offset == 4) throw StateError('Network interrupted');
        },
        onProgress: (sent, _) => progress.add(sent),
      );
      await expectLater(failedTransfer(), throwsStateError);
      expect(progress, [0, 4]);

      final remainder = <int>[];
      await upload.uploadParts(
        partSize: 4,
        startOffset: progress.last,
        sendPart: (_, bytes) async => remainder.addAll(bytes),
        onProgress: (sent, _) => progress.add(sent),
      );
      expect(remainder, [4, 5, 6, 7, 8, 9]);
      expect(progress, [0, 4, 4, 8, 10]);
      upload.close();
      await expectLater(upload.readPart(0, 1), throwsStateError);
    },
    testOn: 'vm',
  );
}
