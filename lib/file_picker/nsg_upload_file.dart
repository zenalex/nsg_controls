import 'dart:math' as math;
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html;

typedef NsgUploadPart = Future<void> Function(int offset, Uint8List bytes);
typedef NsgUploadProgress = void Function(int uploadedBytes, int totalBytes);

/// A selected original that can be transferred without buffering the whole file.
class NsgUploadFile {
  NsgUploadFile._(this._source, this.length);

  final XFile _source;
  final int length;
  Future<html.Blob>? _browserBlob;
  bool _closed = false;

  String get name => _source.name;
  String? get mimeType => _source.mimeType;

  /// Creates a source from selection metadata. The caller owns its lifetime.
  static Future<NsgUploadFile> fromFile(XFile source) async =>
      NsgUploadFile._(source, await source.length());

  /// Releases the browser-backed buffer and prevents new reads.
  void close() {
    _closed = true;
    _browserBlob = null;
  }

  /// Reads only the requested range. Retrying a range returns the same bytes
  /// while the underlying selection remains available and unchanged.
  Future<Uint8List> readPart(int offset, int count) async {
    if (_closed) throw StateError('The selected file is closed');
    RangeError.checkValidRange(offset, offset + count, length);
    if (count == 0) return Uint8List(0);

    final Uint8List bytes;
    if (kIsWeb) {
      final blob = await (_browserBlob ??= _loadBrowserBlob());
      final reader = html.FileReader();
      final read = reader.onLoadEnd.first;
      reader.readAsArrayBuffer(blob.slice(offset, offset + count));
      await read;
      final data = reader.result;
      bytes = switch (data) {
        Uint8List value => value,
        ByteBuffer value => value.asUint8List(),
        _ => throw StateError('Cannot read the selected file'),
      };
    } else {
      final buffer = BytesBuilder(copy: false);
      await for (final chunk in _source.openRead(offset, offset + count)) {
        buffer.add(chunk);
      }
      bytes = buffer.takeBytes();
    }

    if (bytes.length != count) {
      throw StateError('The selected file changed or is no longer available');
    }
    return bytes;
  }

  /// Sends one part at a time, keeping at most one part in use by the uploader.
  /// The transport callback can retry the same bytes and should only return
  /// after the server acknowledges the part.
  Future<void> uploadParts({
    required NsgUploadPart sendPart,
    NsgUploadProgress? onProgress,
    int partSize = 8 * 1024 * 1024,
    int startOffset = 0,
  }) async {
    if (_closed) throw StateError('The selected file is closed');
    RangeError.checkValueInInterval(startOffset, 0, length, 'startOffset');
    if (partSize <= 0) throw ArgumentError.value(partSize, 'partSize');
    onProgress?.call(startOffset, length);
    for (var offset = startOffset; offset < length;) {
      final part = await readPart(offset, math.min(partSize, length - offset));
      await sendPart(offset, part);
      offset += part.length;
      onProgress?.call(offset, length);
    }
  }

  Future<html.Blob> _loadBrowserBlob() async {
    final path = Uri.tryParse(_source.path);
    if (path?.scheme != 'blob') {
      throw ArgumentError('The web upload source must be a selected Blob');
    }
    // Keep a browser-managed Blob, then copy only each requested slice to Dart.
    final request = await html.HttpRequest.request(
      _source.path,
      responseType: 'blob',
    );
    final response = request.response;
    if (response is! html.Blob) {
      throw StateError('Cannot open the selected file');
    }
    return response;
  }
}
