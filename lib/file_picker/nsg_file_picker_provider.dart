import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data' show ByteBuffer;

import 'package:dio/dio.dart' as dio;
import 'package:file_picker/file_picker.dart';
import 'package:file_selector/file_selector.dart' as file;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:nsg_controls/file_picker/nsg_file_picker_object.dart';
import 'package:nsg_controls/file_picker/nsg_upload_file.dart';
import 'package:nsg_controls/nsg_control_options.dart';
import 'package:nsg_controls/widgets/nsg_error_widget.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:universal_html/html.dart' as html;
import 'package:url_launcher/url_launcher_string.dart';

import '../dialog/nsg_future_progress_exception.dart';
import '../helpers.dart';
import '../nsg_progress_dialog.dart';

class NsgFilePickerProvider {
  static List<String> globalAllowedImageFormats = const ['jpeg', 'jpg', 'gif', 'png', 'bmp'];
  static List<String> globalAllowedVideoFormats = const ['mp4', 'mov'];
  static List<String> globalAllowedFileFormats = const ['doc', 'docx', 'rtf', 'xls', 'xlsx', 'pdf', 'rtf', 'csv', 'svg', 'json'];

  static NsgFilePickerObjectType getFileTypeByExtension(String ext) {
    ext = ext.toLowerCase();
    if (globalAllowedImageFormats.contains(ext)) {
      return NsgFilePickerObjectType.image;
    }
    if (globalAllowedVideoFormats.contains(ext)) {
      return NsgFilePickerObjectType.video;
    }
    if (globalAllowedFileFormats.contains(ext)) {
      if (ext == 'pdf') {
        return NsgFilePickerObjectType.pdf;
      } else {
        return NsgFilePickerObjectType.other;
      }
    }

    return NsgFilePickerObjectType.unknown;
  }

  static NsgFilePickerObjectType getFileTypeByPath(String path) {
    var ext = extension(path).replaceAll('.', '').toLowerCase();
    return getFileTypeByExtension(ext);
  }

  static NsgFilePickerObjectType getMobileFileType({required XFile file, Uint8List? fileContent, NsgFilePickerObjectType? fallbackType}) {
    final typeFromPath = getFileTypeByPath(file.path);
    if (typeFromPath != NsgFilePickerObjectType.unknown) {
      return typeFromPath;
    }
    if (fileContent != null && fileContent.isNotEmpty && img.findDecoderForData(fileContent) != null) {
      return NsgFilePickerObjectType.image;
    }
    if (fallbackType != null && fallbackType != NsgFilePickerObjectType.unknown) {
      return fallbackType;
    }
    return NsgFilePickerObjectType.unknown;
  }

  final List<String> allowedImageFormats;
  final List<String> allowedVideoFormats;
  final List<String> allowedFileFormats;

  ///Максимальная ширина картинки. При превышении, картинка будет пережата.
  final double imageMaxWidth;

  ///Максимальная высота картинки. При превышении, картинка будет пережата
  final double imageMaxHeight;

  ///Качество сжатия картинки в jpeg (100 - макс)
  final int imageQuality;

  ///Максимально разрешенный размер файла для выбора. При превышении размера файла, его выбор будет запрещен
  final double fileMaxSize;
  final int maxFilesCount;

  final NsgFilePickerObjectType mobileSelectionType;

  final String savePrefix;

  final bool ignoreMaxSize;

  const NsgFilePickerProvider({
    this.allowedImageFormats = const ['jpeg', 'jpg', 'gif', 'png', 'bmp'],
    this.allowedVideoFormats = const ['mp4', 'mov'],
    this.allowedFileFormats = const ['doc', 'docx', 'rtf', 'xls', 'xlsx', 'pdf', 'rtf', 'csv', 'svg', 'json'],
    this.imageMaxWidth = 1920.0,
    this.imageMaxHeight = 1080.0,
    this.imageQuality = 85,
    this.fileMaxSize = 30000000.0,
    this.ignoreMaxSize = false,
    this.savePrefix = 'NsgFile',
    this.maxFilesCount = 0,
    this.mobileSelectionType = NsgFilePickerObjectType.image,
  });

  Future<void> _showPickerError(String error) async {
    if (Get.context != null) {
      await NsgErrorWidget.showErrorByString(error);
    }
  }

  String get _sizeLimitMessage =>
      tranControls.file_size_exceeded((fileMaxSize / 1024).round().toString());

  static Uint8List _resizeDesktopPhoto((Uint8List, int) input) =>
      Helper.imageResize(bytes: input.$1, maxHeight: input.$2);

  Future<Uint8List> _readWithinLimit(XFile element) async {
    if (!ignoreMaxSize && await element.length() > fileMaxSize) {
      throw FormatException(_sizeLimitMessage);
    }
    final content = await element.readAsBytes();
    if (!ignoreMaxSize && content.length > fileMaxSize) {
      throw FormatException(_sizeLimitMessage);
    }
    return content;
  }

  Future<NsgFilePickerObject?> _createMobilePickerObject(XFile element, {required ESourceType sourceType}) async {
    final fileContent = await _readWithinLimit(element);
    final fileType = getMobileFileType(file: element, fileContent: fileContent, fallbackType: mobileSelectionType);
    final description = basenameWithoutExtension(element.path).isNotEmpty ? basenameWithoutExtension(element.path) : savePrefix;

    if (fileType == NsgFilePickerObjectType.image) {
      return NsgFilePickerObject(
        isNew: true,
        image: Image.memory(fileContent, cacheWidth: math.max(1, imageMaxWidth.round())),
        description: description,
        fileType: fileType,
        fileContent: fileContent,
        filePath: element.path,
        eSourceType: sourceType,
      );
    }
    if (fileType != NsgFilePickerObjectType.unknown) {
      return NsgFilePickerObject(
        isNew: true,
        file: File(element.path),
        image: null,
        fileContent: fileContent,
        description: description,
        fileType: fileType,
        filePath: element.path,
        eSourceType: sourceType,
      );
    }
    return null;
  }

  Future<List<NsgFilePickerObject>> _prepareMobileSelection(
    List<XFile> files, {
    required ESourceType sourceType,
  }) async {
    final selected = <NsgFilePickerObject>[];
    try {
      for (final file in files) {
        final item = await _createMobilePickerObject(file, sourceType: sourceType);
        if (item == null) throw FormatException(tranControls.unsupported_format);
        selected.add(item);
      }
      return selected;
    } catch (error) {
      await _showPickerError(error is FormatException ? error.message : error.toString());
      return [];
    }
  }

  /// Call during Android startup when the app has a pending media draft.
  /// The app must restore that draft and let the user review the recovered files.
  Future<List<XFile>> recoverAndroidSelection() async {
    if (kIsWeb || !Platform.isAndroid) return [];
    final result = await ImagePicker().retrieveLostData();
    final error = result.exception;
    if (error != null) throw error;
    return result.files ?? [];
  }

  /// Selects one original for a binary/chunked upload. Complete the operation
  /// inside [useFile] so the browser can release the selected Blob on exit.
  Future<T?> withUploadFile<T>(
    Future<T> Function(NsgUploadFile selected) useFile, {
    int? maxBytes,
  }) async {
    if (maxBytes != null && maxBytes <= 0) {
      throw ArgumentError.value(maxBytes, 'maxBytes');
    }
    final extensions = [...allowedImageFormats, ...allowedVideoFormats, ...allowedFileFormats];
    if (extensions.isEmpty) return null;
    final file.XFile? selected;
    if (kIsWeb) {
      selected = await file.openFile(
        acceptedTypeGroups: [file.XTypeGroup(extensions: extensions)],
      );
    } else {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: extensions,
        withData: false,
      );
      selected = result?.xFiles.single;
    }
    if (selected == null) return null;
    NsgUploadFile? upload;
    try {
      final ext = extension(selected.name).replaceFirst('.', '').toLowerCase();
      if (!extensions.any((value) => value.toLowerCase() == ext)) {
        throw FormatException(tranControls.unsupported_format);
      }
      upload = await NsgUploadFile.fromFile(selected);
      if (maxBytes != null && upload.length > maxBytes) {
        throw FormatException(
          tranControls.file_size_exceeded((maxBytes / 1024).round().toString()),
        );
      }
      return await useFile(upload);
    } finally {
      upload?.close();
      if (kIsWeb) html.Url.revokeObjectUrl(selected.path);
    }
  }

  Future<List<NsgFilePickerObject>> autoSelectPicker({bool oneFile = false, ESourceType eSourceType = ESourceType.auto, BuildContext? mainContext}) async {
    /* ------------------------------------------------------------------- Если Веб ------------------------------------------------------------------- */
    if (kIsWeb) {
      return galleryImage(oneFile: oneFile);
      /* ------------------------------------------------------------ Если Windows или MacOs ------------------------------------------------------------ */
    } else if (GetPlatform.isWindows || GetPlatform.isMacOS) {
      return pickFile(oneFile: oneFile);
    } else {
      if (eSourceType == ESourceType.auto && mainContext != null) {
        var type = await showSourceTypeDialog(mainContext);
        if (type != null) {
          eSourceType = type;
        } else {
          return [];
        }
      } else if (eSourceType == ESourceType.auto && mainContext == null) {
        eSourceType = ESourceType.gallery;
      }
      switch (eSourceType) {
        case ESourceType.camera:
          return cameraImage(oneFile: oneFile);
        case ESourceType.gallery:
          return galleryImage(oneFile: oneFile);
        case ESourceType.files:
          return pickFile(oneFile: oneFile);
        default:
          return pickFile(oneFile: oneFile);
      }
    }
  }

  Future<List<NsgFilePickerObject>> galleryImage({bool oneFile = false}) async {
    List<NsgFilePickerObject> objectsList = [];
    String? error;
    if (kIsWeb) {
      return _selectWebFilesWithErrorDialog(oneFile: oneFile);
    }
    if (GetPlatform.isWindows || GetPlatform.isLinux) {
      /* --------------------------------------------- Галерея Windows и Linux -------------------------------------------- */

      FilePickerResult? result;
      await nsgFutureProgressAndException(
        func: () async {
          result = await FilePicker.platform.pickFiles(
            type: FileType.custom,
            allowedExtensions: [...allowedFileFormats, ...allowedImageFormats, ...allowedVideoFormats],
            allowMultiple: !oneFile,
          );
        },
      );

      if (result != null) {
        for (var element in result!.files) {
          var fileType = getFileTypeByPath(element.name);
          Uint8List? fileContent;
          if (element.path != null) {
            try {
              fileContent = await _readWithinLimit(XFile(element.path!));
            } on FormatException catch (ex) {
              error = ex.message;
              continue;
            }
          }

          if (!GetPlatform.isLinux) {
            if (fileType == NsgFilePickerObjectType.image) {
              objectsList.add(
                NsgFilePickerObject(
                  isNew: true,
                  image: Image.file(File(element.name.toString())),
                  description: basenameWithoutExtension(element.name.toString()),
                  fileType: fileType,
                  fileContent: fileContent,
                  filePath: element.path ?? '',
                ),
              );
            } else if (fileType != NsgFilePickerObjectType.unknown) {
              objectsList.add(
                NsgFilePickerObject(
                  isNew: true,
                  file: File(element.name),
                  image: null,
                  fileContent: fileContent,
                  description: basenameWithoutExtension(element.name),
                  fileType: fileType,
                  filePath: element.path ?? '',
                ),
              );
            } else {
              error = '${fileType.toString().toUpperCase()} - ${tranControls.unsupported_format}';
            }
          }
          if (GetPlatform.isLinux) {
            if (fileType == NsgFilePickerObjectType.image) {
              objectsList.add(
                NsgFilePickerObject(
                  isNew: true,
                  image: Image.file(File(element.path.toString())),
                  description: basenameWithoutExtension(element.path.toString()),
                  fileType: fileType,
                  fileContent: fileContent,
                  filePath: element.path.toString(),
                ),
              );
            } else if (fileType != NsgFilePickerObjectType.unknown) {
              objectsList.add(
                NsgFilePickerObject(
                  isNew: true,
                  file: File(element.name),
                  image: null,
                  fileContent: fileContent,
                  description: basenameWithoutExtension(element.name),
                  fileType: fileType,
                  filePath: element.path ?? '',
                ),
              );
            } else {
              error = '${fileType.toString().toUpperCase()} - ${tranControls.unsupported_format}';
            }
          }
        }
      }

      /* ---------------------------------------------- Галерея на мобильных ---------------------------------------------- */
    } else if (GetPlatform.isMacOS) {
      /* ------------------------------------------- Галерея MacOS (файл пикер) ------------------------------------------- */
      var jpgsTypeGroup = const file.XTypeGroup(label: 'JPEGs', extensions: <String>['jpg', 'jpeg']);
      var pngTypeGroup = const file.XTypeGroup(label: 'PNGs', extensions: <String>['png']);
      var pdfTypeGroup = const file.XTypeGroup(label: 'PDFs', extensions: <String>['pdf']);
      List<XFile> result = await file.openFiles(acceptedTypeGroups: <file.XTypeGroup>[jpgsTypeGroup, pngTypeGroup, pdfTypeGroup]);

      if (result.isNotEmpty) {
        /// Если стоит ограничение на 1 файл
        if (oneFile) {
          result = [result[0]];
          objectsList.clear();
        }
        for (var element in result) {
          var fileType = getFileTypeByPath(element.path);
          final Uint8List fileContent;
          try {
            fileContent = await _readWithinLimit(element);
          } on FormatException catch (ex) {
            error = ex.message;
            continue;
          }
          if (fileType == NsgFilePickerObjectType.image) {
            objectsList.add(
              NsgFilePickerObject(
                isNew: true,
                image: Image.file(File(element.path)),
                description: basenameWithoutExtension(element.path),
                fileType: fileType,
                fileContent: fileContent,
                filePath: element.path,
              ),
            );
          } else if (fileType != NsgFilePickerObjectType.unknown) {
            objectsList.add(
              NsgFilePickerObject(
                isNew: true,
                file: File(element.path),
                image: null,
                fileContent: fileContent,
                description: basenameWithoutExtension(element.path),
                fileType: fileType,
                filePath: element.path,
              ),
            );
          } else {
            error = '${fileType.toString().toUpperCase()} - ${tranControls.unsupported_format}';
          }
        }
      }
    } else {
      /* ---------------------------------------------- Галерея на мобильных ---------------------------------------------- */
      List<XFile> result = [];

      try {
        if (mobileSelectionType == NsgFilePickerObjectType.image) {
          if (oneFile) {
            var image = await ImagePicker().pickImage(
              source: ImageSource.gallery,
              imageQuality: imageQuality,
              maxWidth: imageMaxWidth,
              maxHeight: imageMaxHeight,
            );
            if (image != null) {
              result = [image];
            }
          } else {
            result = await ImagePicker().pickMultiImage(imageQuality: imageQuality, maxWidth: imageMaxWidth, maxHeight: imageMaxHeight);
          }
        } else if (mobileSelectionType == NsgFilePickerObjectType.video) {
          var video = await ImagePicker().pickVideo(source: ImageSource.gallery);
          if (video != null) {
            result = [video];
          }
        }
      } catch (ex) {
        final errorText = ex.toString();
        await _showPickerError(errorText);
        return [];
      }

      return _prepareMobileSelection(
        oneFile ? result.take(1).toList() : result,
        sourceType: ESourceType.gallery,
      );
    }

    if (error == null) {
      return (objectsList);
    } else {
      await _showPickerError(error);
      return [];
    }
  }

  Future<List<NsgFilePickerObject>> _selectWebFilesWithErrorDialog({
    required bool oneFile,
    file.XFile? selectedWebFile,
  }) async {
    try {
      return await _pickWebFiles(oneFile: oneFile, selectedWebFile: selectedWebFile);
    } catch (error) {
      await _showPickerError(error is FormatException ? error.message : error.toString());
      return [];
    }
  }

  Future<List<NsgFilePickerObject>> _pickWebFiles({
    required bool oneFile,
    file.XFile? selectedWebFile,
  }) async {
    final extensions = [
      ...allowedImageFormats,
      ...allowedVideoFormats,
      ...allowedFileFormats,
    ];
    if (extensions.isEmpty) return [];
    final type = file.XTypeGroup(extensions: extensions);
    final files = selectedWebFile != null
        ? [selectedWebFile]
        : oneFile
        ? [
            await file.openFile(acceptedTypeGroups: [type]),
          ].nonNulls.toList()
        : await file.openFiles(acceptedTypeGroups: [type]);
    if (files.isEmpty) return [];
    final progress = NsgProgressDialog();
    try {
      progress.show();
      return [
        for (final selected in files)
          await prepareWebFile(selected, allowedExtensions: extensions),
      ];
    } finally {
      progress.hide();
      if (selectedWebFile == null) {
        for (final selected in files) {
          html.Url.revokeObjectUrl(selected.path);
        }
      }
    }
  }

  @visibleForTesting
  Future<NsgFilePickerObject> prepareWebFile(
    file.XFile selected, {
    required List<String> allowedExtensions,
  }) async {
    final name = selected.name;
    final ext = extension(name).replaceFirst('.', '').toLowerCase();
    final type = getFileTypeByExtension(ext);
    if (!allowedExtensions.any((value) => value.toLowerCase() == ext) ||
        type == NsgFilePickerObjectType.unknown) {
      throw FormatException('$name - ${tranControls.unsupported_format}');
    }

    final isImage = type == NsgFilePickerObjectType.image;
    final Uint8List bytes;
    if (isImage) {
      try {
        bytes = await _resizeWebImage(selected);
      } catch (_) {
        throw FormatException('$name - ${tranControls.unsupported_format}');
      }
    } else {
      bytes = await _readWithinLimit(selected);
    }
    if (isImage && !ignoreMaxSize && bytes.length > fileMaxSize) {
      throw FormatException(_sizeLimitMessage);
    }

    return NsgFilePickerObject(
      isNew: true,
      image: isImage ? Image.memory(bytes) : null,
      description: basenameWithoutExtension(name),
      fileType: type,
      filePath: name,
      fileContent: bytes,
    );
  }

  Future<Uint8List> _resizeWebImage(file.XFile selected) async {
    final image = html.ImageElement()..src = selected.path;
    await image.decode();
    // The universal_html fallback declares these dimensions nullable.
    // ignore: unnecessary_nullable_for_final_variable_declarations
    final int? width = image.naturalWidth;
    // ignore: unnecessary_nullable_for_final_variable_declarations
    final int? height = image.naturalHeight;
    if (width == null || height == null || width <= 0 || height <= 0) {
      throw StateError('Invalid image dimensions');
    }
    final scale = math.min(
      1.0,
      math.min(imageMaxWidth / width, imageMaxHeight / height),
    );
    final targetWidth = math.max(1, (width * scale).round());
    final targetHeight = math.max(1, (height * scale).round());
    final canvas = html.CanvasElement(
      width: targetWidth,
      height: targetHeight,
    );
    canvas.context2D.drawImageScaled(image, 0, 0, targetWidth, targetHeight);
    final isPng = Helper.isPng(await selected.openRead(0, 8).first);
    final blob = await canvas.toBlob(
      isPng ? 'image/png' : 'image/jpeg',
      imageQuality / 100,
    );
    final reader = html.FileReader();
    final read = reader.onLoadEnd.first;
    reader.readAsArrayBuffer(blob);
    await read;
    final result = reader.result;
    if (result is ByteBuffer) return result.asUint8List();
    if (result is Uint8List) return result;
    throw StateError('Cannot read prepared image');
  }

  /// Pick an image
  Future<List<NsgFilePickerObject>> pickFile({bool oneFile = false}) async {
    if (kIsWeb) return _pickWebFiles(oneFile: oneFile);
    String? error;
    List<NsgFilePickerObject> objectsList = [];
    FilePickerResult? result;
    await nsgFutureProgressAndException(
      func: () async {
        result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: [...allowedFileFormats, ...allowedImageFormats, ...allowedVideoFormats],
          allowMultiple: !oneFile,
        );
      },
    );
    if (result != null) {
      for (var element in result!.files) {
        var fileType = getFileTypeByPath(element.name);
        final resizePhoto = GetPlatform.isWindows && fileType == NsgFilePickerObjectType.image;
        if (!resizePhoto && !ignoreMaxSize && element.size > fileMaxSize) {
          error = _sizeLimitMessage;
          continue;
        }

        if (GetPlatform.isWindows) {
          if (element.path != null) {
            var file = File(element.path!);
            Uint8List asBytes;
            if (resizePhoto) {
              try {
                asBytes = await compute(
                  _resizeDesktopPhoto,
                  (await file.readAsBytes(), imageMaxHeight.toInt()),
                );
              } catch (_) {
                error = '${element.name} - ${tranControls.unsupported_format}';
                continue;
              }
              if (!ignoreMaxSize && (asBytes.length) > fileMaxSize) {
                error = _sizeLimitMessage;
                continue;
              }
            } else {
              asBytes = await _readWithinLimit(XFile(file.path));
            }
            if (fileType == NsgFilePickerObjectType.image) {
              objectsList.add(
                NsgFilePickerObject(
                  isNew: true,
                  file: file,
                  fileContent: asBytes,
                  image: Image.memory(asBytes),
                  description: basenameWithoutExtension(element.name.toString()),
                  fileType: fileType,
                  filePath: element.path ?? '',
                ),
              );
            } else if (fileType != NsgFilePickerObjectType.unknown) {
              objectsList.add(
                NsgFilePickerObject(
                  isNew: true,
                  file: file,
                  image: null,
                  description: basenameWithoutExtension(element.name),
                  fileType: fileType,
                  fileContent: asBytes,
                  filePath: element.path ?? '',
                ),
              );
            } else {
              error = '${fileType.toString().toUpperCase()} - ${tranControls.unsupported_format}';
            }
          } else {
            error = '${element.path} - ${tranControls.path_error}';
          }
        }
        if (GetPlatform.isLinux || GetPlatform.isMacOS || GetPlatform.isAndroid || GetPlatform.isIOS) {
          Uint8List? fileContent;
          if (element.path != null) {
            fileContent = await _readWithinLimit(XFile(element.path!));
          }
          if (fileType == NsgFilePickerObjectType.image) {
            objectsList.add(
              NsgFilePickerObject(
                isNew: true,
                image: Image.file(File(element.path.toString())),
                description: basenameWithoutExtension(element.name.toString()),
                fileType: fileType,
                fileContent: fileContent,
                filePath: element.path ?? '',
              ),
            );
          } else if (fileType != NsgFilePickerObjectType.unknown) {
            objectsList.add(
              NsgFilePickerObject(
                isNew: true,
                file: File(element.name),
                image: null,
                fileContent: fileContent,
                description: basenameWithoutExtension(element.name),
                fileType: fileType,
                filePath: element.path ?? '',
              ),
            );
          } else {
            error = '${fileType.toString().toUpperCase()} - ${tranControls.unsupported_format}';
          }
        }
      }
    }

    if (error == null) {
      return (objectsList);
    } else {
      throw Exception(error);
    }
  }

  /// Capture a photo
  Future<List<NsgFilePickerObject>> cameraImage({bool oneFile = false}) async {
    List<XFile> result = [];

    try {
      if (mobileSelectionType == NsgFilePickerObjectType.image) {
        var image = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: imageQuality, maxWidth: imageMaxWidth, maxHeight: imageMaxHeight);
        if (image != null) {
          result = [image];
        }
      } else if (mobileSelectionType == NsgFilePickerObjectType.video) {
        var video = await ImagePicker().pickVideo(source: ImageSource.camera);
        //TODO_FUTURE: Не работает пикер видео!
        if (video != null) {
          result = [video];
        }
      }
    } catch (ex) {
      final errorText = ex.toString();
      await _showPickerError(errorText);
      return [];
    }

    return _prepareMobileSelection(
      oneFile ? result.take(1).toList() : result,
      sourceType: ESourceType.camera,
    );
  }

  Future saveFile(NsgFilePickerObject fileObject, {String? customFileName, String? customPrefix}) async {
    FileType fileType = FileType.any;
    switch (fileObject.fileType) {
      case NsgFilePickerObjectType.image:
        fileType = FileType.image;
        break;
      case NsgFilePickerObjectType.video:
        fileType = FileType.video;
        break;
      case NsgFilePickerObjectType.pdf:
        fileType = FileType.any;
        break;
      default:
        fileType = FileType.any;
    }
    if (!kIsWeb) {
      if (!GetPlatform.isAndroid && !GetPlatform.isIOS) {
        var fileName = await FilePicker.platform.saveFile(
          dialogTitle: tranControls.save_file,
          type: fileType,
          allowedExtensions: [extension(fileObject.filePath).replaceAll('.', '')],
        );
        if (fileName == null) return;
        var ext = extension(fileName);
        if (ext.isEmpty) {
          fileName += extension(fileObject.filePath);
        }

        dio.Dio io = dio.Dio();
        await io.download(fileObject.filePath, fileName, onReceiveProgress: (receivedBytes, totalBytes) {});
        //fileName = '/Users/zenalex/Downloads/ttt.docx';
        fileName = Uri.encodeFull(fileName);
        await launchUrlString('file:$fileName');
      } else {
        String fileName = customFileName ?? '${customPrefix ?? savePrefix}${extension(fileObject.filePath)}';
        Directory appDir;
        if (Platform.isIOS) {
          appDir = await getApplicationDocumentsDirectory();
        } else {
          appDir = Directory('/storage/emulated/0/Download');
        }

        String filePath = '${appDir.path}/$fileName';
        dio.Dio io = dio.Dio();
        await io.download(fileObject.filePath, filePath, onReceiveProgress: (receivedBytes, totalBytes) {});
      }
    }
    if (kIsWeb) {
      try {
        final response = await http.get(Uri.parse(fileObject.filePath));

        if (response.statusCode == 200) {
          final blob = html.Blob([response.bodyBytes]);

          final url = html.Url.createObjectUrlFromBlob(blob);

          final anchor = html.AnchorElement(href: url)
            ..setAttribute("download", customFileName ?? '${customPrefix ?? savePrefix}${extension(fileObject.filePath)}');
          anchor.click();

          html.Url.revokeObjectUrl(url);
        } else {
          Get.snackbar(tranControls.failed_download, tranControls.failed_download_try_again);
        }
      } catch (e) {
        Get.snackbar(tranControls.error, '${tranControls.error_file_download}: $e');
      }
    }
  }

  Future<ESourceType?> showSourceTypeDialog(BuildContext context) async {
    ESourceType? eSourceType = ESourceType.gallery;
    if (GetPlatform.isMobile) {
      eSourceType = await showModalBottomSheet<ESourceType>(
        context: context,
        builder: (context) {
          return Card(
            color: nsgtheme.colorBase.c20,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.pop(context, ESourceType.gallery);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: ControlOptions.instance.colorBase),
                      child: Icon(Icons.image_outlined, size: 50, color: ControlOptions.instance.colorPrimary),
                    ),
                  ),
                  const Padding(padding: EdgeInsets.only(right: 10)),
                  InkWell(
                    onTap: () {
                      Navigator.pop(context, ESourceType.camera);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: ControlOptions.instance.colorBase),
                      child: Icon(Icons.photo_camera, size: 50, color: ControlOptions.instance.colorPrimary),
                    ),
                  ),
                  const Padding(padding: EdgeInsets.only(right: 10)),
                  InkWell(
                    onTap: () {
                      Navigator.pop(context, ESourceType.files);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: ControlOptions.instance.colorBase),
                      child: Icon(Icons.file_open_rounded, size: 50, color: ControlOptions.instance.colorPrimary),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
    return eSourceType;
  }
}

extension NsgWebFileSelection on NsgFilePickerProvider {
  /// Prepares a file already selected by the user on web.
  /// The caller owns its browser URL and releases it after this call completes.
  Future<List<NsgFilePickerObject>> prepareSelectedWebFile(file.XFile selected) {
    if (!kIsWeb) {
      throw UnsupportedError('Preparing a preselected web file requires web');
    }
    return _selectWebFilesWithErrorDialog(oneFile: true, selectedWebFile: selected);
  }
}

enum ESourceType { gallery, camera, files, auto }
