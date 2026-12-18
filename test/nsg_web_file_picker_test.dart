import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:nsg_controls/file_picker/nsg_file_picker_object.dart';
import 'package:nsg_controls/file_picker/nsg_file_picker_provider.dart';
import 'package:universal_html/html.dart' as html;

class _MetadataOnlyVideo extends XFile {
  _MetadataOnlyVideo()
    : super('review.mp4', name: 'review.mp4', length: 145000000);

  bool read = false;

  @override
  Future<int> length() async => 145000000;

  @override
  Future<Uint8List> readAsBytes() async {
    read = true;
    throw StateError('The picker must reject this video using its metadata');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('rejects a 145 MB video before reading its bytes', (
    tester,
  ) async {
    await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));
    await tester.pumpAndSettle();
    final video = _MetadataOnlyVideo();

    await expectLater(
      const NsgFilePickerProvider(
        fileMaxSize: 10000000,
      ).prepareWebFile(video, allowedExtensions: ['mp4']),
      throwsFormatException,
    );
    expect(video.read, isFalse);
  });

  test(
    'passes an accepted video through as bytes with the video type',
    () async {
      final bytes = Uint8List.fromList([0, 0, 0, 24, 102, 116, 121, 112]);
      final result = await const NsgFilePickerProvider().prepareWebFile(
        XFile.fromData(bytes, path: 'review.MP4', name: 'review.MP4'),
        allowedExtensions: ['mp4'],
      );

      expect(result.fileType, NsgFilePickerObjectType.video);
      expect(result.filePath, 'review.MP4');
      expect(result.fileContent, bytes);
      expect(result.file, isNull);
    },
  );

  test(
    'resizes a 20 MP portrait in the browser and preserves PNG alpha',
    () async {
      final canvas = html.CanvasElement(width: 4000, height: 5000);
      canvas.context2D
        ..fillStyle = '#3579cd'
        ..fillRect(0, 0, 2000, 5000);
      final blob = await canvas.toBlob('image/png');
      final url = html.Url.createObjectUrlFromBlob(blob);
      addTearDown(() => html.Url.revokeObjectUrl(url));

      final result = await const NsgFilePickerProvider().prepareWebFile(
        XFile(url, name: 'portrait.png', length: blob.size),
        allowedExtensions: ['png'],
      );
      final decoded = img.decodePng(result.fileContent!)!;

      expect(result.fileType, NsgFilePickerObjectType.image);
      expect(decoded.width, 864);
      expect(decoded.height, 1080);
      expect(decoded.getPixel(800, 100).a, 0);
    },
    testOn: 'browser',
  );

  testWidgets(
    'prepares externally selected PNG and JPEG through the web picker without releasing the URL',
    (tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: SizedBox()));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final canvas = html.CanvasElement(width: 16, height: 12);
        const picker = NsgFilePickerProvider();
        for (final extension in ['png', 'jpeg']) {
          final blob = await canvas.toBlob('image/$extension');
          final url = html.Url.createObjectUrlFromBlob(blob);
          try {
            final file = XFile(url, name: 'logo.$extension', length: blob.size);
            final selected = await picker.autoSelectPicker(
              selectedWebFile: file,
            );
            expect(selected.single.fileType, NsgFilePickerObjectType.image);
            expect(img.decodeImage(selected.single.fileContent!)!.width, 16);
            expect(await file.readAsBytes(), isNotEmpty);
          } finally {
            html.Url.revokeObjectUrl(url);
          }
        }
      });
    },
    skip: !kIsWeb,
  );
}
