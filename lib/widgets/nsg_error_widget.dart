import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:nsg_controls/widgets/nsg_snackbar.dart';
import 'package:nsg_data/nsgApiException.dart';
import 'package:share_plus/share_plus.dart';
import '../nsg_button.dart';
import '../nsg_control_options.dart';
import '../nsg_popup.dart';

// This function is triggered when the copy icon is pressed
Future _copyToClipboard(String text, BuildContext dialogContext) async {
  await Clipboard.setData(ClipboardData(text: text));

  nsgSnackbar(text: NsgErrorWidget.textCopiedToClipboard, type: NsgSnarkBarType.info);
}

///Класс для отображение ошибок для пользователю
class NsgErrorWidget {
  /// Подписи диалога ошибки. Умолчания — русские строки прежних версий:
  /// приложение, которое их не задаёт, увидит прежнее поведение. Приложение
  /// с локализацией выставляет значения при старте и при смене языка.
  static const String _defaultTextCopy = 'Копировать';
  static const String _defaultTextCopiedToClipboard = 'Скопировано в буфер обмена';
  static const String _defaultTextShare = 'Переслать';
  static const String _defaultTextShareSubject = 'Отправить текст ошибки';

  /// Кнопка копирования текста ошибки.
  static String textCopy = _defaultTextCopy;

  /// Снэкбар после копирования текста ошибки.
  static String textCopiedToClipboard = _defaultTextCopiedToClipboard;

  /// Кнопка пересылки текста ошибки.
  static String textShare = _defaultTextShare;

  /// Тема сообщения при пересылке текста ошибки.
  static String textShareSubject = _defaultTextShareSubject;

  /// Заголовок и текст окна [showError] от приложения. `null` в ответе или
  /// незаданное поле — прежнее окно: «ERROR код» и текст ошибки.
  ///
  /// Меняется только показ: сама ошибка с её кодом и текстом остаётся прежней.
  static ({String title, String message})? Function(Exception ex)? errorTextResolver;

  /// Возвращает подписи к русским умолчаниям и снимает [errorTextResolver].
  static void resetTexts() {
    errorTextResolver = null;
    textCopy = _defaultTextCopy;
    textCopiedToClipboard = _defaultTextCopiedToClipboard;
    textShare = _defaultTextShare;
    textShareSubject = _defaultTextShareSubject;
  }

  static Future showErrorByString(String errorMessage, {String title = 'ERROR'}) async {
    await _showError(errorMessage, title);
  }

  static Future showError(Exception ex, {bool showFullError = true}) async {
    final custom = _resolveErrorText(ex);
    if (custom != null) {
      await _showError(custom.message, custom.title);
      return;
    }

    String message = ex.toString();

    String title = 'ERROR ';
    if (ex is NsgApiException) {
      message = ex.error.message ?? '';
      title += ex.error.code?.toString() ?? '';
    }
    message = extractErrorMessage(message);
    if (showFullError) {
      await _showError(message, title);
    } else {
      var split = splitErrorMessage(message);
      // Если фильтр не нашёл "человеческой" строки — показываем оригинальный
      // текст, чтобы не терять диагностическую информацию (CORS, network и т.п.).
      var fallback = message.trim().isNotEmpty ? message : 'Empty message';
      await _showError(split.message ?? fallback, title);
    }
  }

  /// Сбой подстановки не должен скрыть исходную ошибку — тогда окно прежнее.
  static ({String title, String message})? _resolveErrorText(Exception ex) {
    try {
      return errorTextResolver?.call(ex);
    } catch (e) {
      debugPrint('NsgErrorWidget.errorTextResolver: $e');
      return null;
    }
  }

  static String extractErrorMessage(String error) {
    // Ищем код ошибки (например, 500)
    //final codeMatch = RegExp(r'^\d+').firstMatch(error);
    //final code = codeMatch != null ? codeMatch.group(0) : '';

    // Ищем первую строку с русским текстом (например, "Хет-триков")
    final lines = error.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    //String? message;
    for (final line in lines) {
      // Пропускаем строки, похожие на stacktrace и url
      if (line.contains('://') || line.contains('->') || RegExp(r'^\d+').hasMatch(line)) continue;
      // // Берём первую строку с кириллицей или буквой
      // if (RegExp(r'[А-Яа-яA-Za-z]').hasMatch(line)) {
      //   message = line;
      //   break;
      // }
    }

    // // Собираем результат
    // if (code != null && code.isNotEmpty && message != null) {
    //   return '$code. $message';
    // } else if (code != null && code.isNotEmpty) {
    //   return code;
    // } else if (message != null) {
    //   return message;
    // }
    return error;
  }

  static ({String? error, String? message, String? code}) splitErrorMessage(String error) {
    // Ищем код ошибки (например, 500)
    final codeMatch = RegExp(r'^\d+').firstMatch(error);
    final code = codeMatch != null ? codeMatch.group(0) : '';

    // Ищем первую строку с русским текстом (например, "Хет-триков")
    final lines = error.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    String? message;
    for (final line in lines) {
      // Пропускаем строки, похожие на stacktrace и url
      if (line.contains('://') || line.contains('->') || RegExp(r'^\d+').hasMatch(line)) continue;
      // Берём первую строку с кириллицей или буквой
      if (RegExp(r'[А-Яа-яA-Za-z]').hasMatch(line)) {
        message = line;
        break;
      }
    }

    return (error: error, message: message, code: code);
  }

  static Future _showError(String errorMessage, String title) async {
    // #659 (GT-697): Get.dialog падал null-check, когда нет активного overlay/
    // navigator (ошибка прилетела во время перехода или до готовности UI) —
    // падал сам показ ошибки. Guard: нет контекста для диалога → логируем и
    // выходим, без краша.
    //
    // titan-112, GlitchTip #3635: старый гард требовал, чтобы оба контекста
    // были null, а Get.dialog разыменовывает именно Get.context (`context!`
    // внутри ExtensionDialog.dialog). При живом overlayContext и мёртвом
    // Get.context мы всё равно падали — причём в колбэке кадра, т.е. fatal.
    // Проверяем ровно то, что нужно диалогу, плюс что элемент ещё в дереве.
    // Get.context не возвращает null, а бросает исключение, если GetRoot не в
    // дереве, — поэтому под try.
    BuildContext? dialogContext;
    try {
      dialogContext = Get.context;
    } catch (_) {
      dialogContext = null;
    }
    if (dialogContext == null || !dialogContext.mounted) {
      debugPrint(
        'NsgErrorWidget._showError: нет живого context — диалог ошибки пропущен ($title): $errorMessage',
      );
      return;
    }
    try {
      await Get.dialog(
        Builder(
          builder: (dialogContext) {
            return NsgPopUp(
              showCloseButton: true,
              hideBackButton: true,
              title: title,
              getContent: () => [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                  child: Text(errorMessage, style: TextStyle(color: ControlOptions.instance.colorText)),
                ),
              ],
              contentBottom: Container(
                padding: const EdgeInsets.all(5.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                      child: NsgButton(
                        margin: EdgeInsets.zero,
                        width: 150,
                        height: 40,
                        icon: Icons.copy,
                        text: NsgErrorWidget.textCopy,
                        onPressed: () {
                          _copyToClipboard(errorMessage, dialogContext);
                        },
                      ),
                    ),
                    const SizedBox(width: 15),
                    Center(
                      child: NsgButton(
                        margin: EdgeInsets.zero,
                        width: 150,
                        height: 40,
                        icon: Icons.share,
                        text: NsgErrorWidget.textShare,
                        onPressed: () {
                          SharePlus.instance.share(ShareParams(text: errorMessage, subject: NsgErrorWidget.textShareSubject));
                        },
                      ),
                    ),
                  ],
                ),
              ),
              onConfirm: () {
                //print(widget.imageList.indexOf(_selected));

                //setState(() {});
                Get.back();
              },
            );
          },
        ),
        barrierDismissible: false,
      );
    } catch (e) {
      // Показ ошибки не должен сам становиться ошибкой: гард выше ловит
      // отсутствие контекста, но Get.dialog может упасть и на гонке с
      // перестроением дерева. Диагностика уже ушла в лог/Sentry выше по стеку.
      debugPrint('NsgErrorWidget._showError: не удалось показать диалог ($title): $e');
    }
  }
}
