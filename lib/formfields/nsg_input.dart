// ignore_for_file: prefer_const_constructors

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:nsg_controls/formfields/nsg_position_boolBox.dart';
import 'package:nsg_controls/formfields/nsg_switch_horizontal.dart';
import 'package:nsg_controls/helpers.dart';
import 'package:nsg_controls/nsg_controls.dart';
import 'package:nsg_data/controllers/nsg_controller_regime.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:hovering/hovering.dart';
import 'package:flutter/material.dart';
import 'package:nsg_data/nsg_data.dart';
import 'package:nsg_controls/formfields/nsg_field_type.dart';

import 'nsg_input_selection_widget_type.dart';

part 'nsg_phone_code_field.dart';

class NsgInput extends StatefulWidget {
  final String label;
  final Color? labelColor;
  final bool disabled;
  final bool? gesture;
  final double? fontSize;
  final EdgeInsets? margin;
  final String? hint;
  final Widget? widget;
  final double borderRadius;
  final Function(NsgDataItem item)? onChanged;
  final Function(bool value)? onFocusChanged;
  final VoidCallback? onPressed;
  final Function(NsgDataItem item, String fieldName)? onEditingComplete;
  final Function(NsgDataItem item, String fieldName)? onFieldSubmitted;
  final int maxLines;
  final int minLines;

  /// Дефолтный ISO-код страны, например: 'RU'.
  final String? countryCodeInitial;

  /// Допустимые ISO-коды стран, например: ['RU', 'IN', 'TH'].
  final List<String>? countryCodes;

  ///Для обработки нажатия на физические кнопки при нахождении в фокусе
  final KeyEventResult Function(FocusNode focus, KeyEvent event)? onKeyEvent;

  /// Максимальное количество символов
  final int? maxLenght;

  /// Виджет для Bool переключателя, если нужно что-то сложнее простой текстовой строки
  final Widget? child;

  /// Автовокус на поле при входе на страницу
  final bool autofocus;

  /// Красный текст валидации под текстовым полем
  final String validateText;

  /// Обязательное поле (будет помечено звездочкой)
  final bool? required;

  /// Высота
  //final double? height;

  /// Картинки для выводя рядом с текстом
  final List<String>? imagesList;

  /// Объект, значение поля которого отображается
  final NsgDataItem dataItem;

  /// Поле для отображения и задания значения
  final String fieldName;

  /// Контроллер
  final NsgDataController? controller;

  /// Контроллер для выбора связанного значения
  final NsgBaseController? selectionController;

  /// Внешний вид отображение Selection (колонка или грид)
  final NsgInputSelectionWidgetType selectionWidgetType;

  /// Контроллер, которому будет подаваться update при изменении значения в Input
  final NsgDataController? updateController;

  /// Функция прорисовки строки
  final Widget Function(NsgDataItem, bool)? rowWidget;

  /// Тип поля ввода. Если тип не задан (NsgInputType.autoselect), он будет выбран автоматически,
  /// исходя из типа данных поля объекта
  final NsgInputType inputType;

  /// В случае задания формы для подбора значений для ссылочный полей, вместо стандартной формы будет выполнен переход
  /// на данную форму в режиме контроллера выбор значения
  final String selectionForm;

  /// Тип клавиатуры
  final TextInputType? keyboard;

  /// Маска текста
  final String? mask;

  /// Поле с телефоном и специальной маской для телефонов разных стран
  /// Поле с российским номером автомобиля и автокорректировкой символов
  final NsgInputMaskType? maskType;

  ///При работе с enum можно задать возможные варианты для выбора, если не заданы, будут предложены все
  final List<NsgDataItem>? itemsToSelect;

  /// Show enum choices below the field instead of the selection dialog.
  /// Other field types and the default modal selection are unchanged.
  final bool enumDropdown;

  /// Показывать label
  final bool? showLabel;

  /// Показывать иконку удаления
  final bool showDeleteIcon;

  /// Выравнивание текста
  final TextAlign textAlign;

  /// Выравнивание лейбла
  final AlignmentGeometry labelAlign;

  /// Тип поля ввода
  final TextFormFieldType? textFormFieldType;

  /// Цвет границ поля ввода
  final Color? borderColor;

  /// Закрашивать ли поле цветом
  final bool? filled;

  /// Цвет окрашивания поля
  final Color? filledColor;

  /// Поджимать поле по высоте (встроенный параметр в textForField)
  final bool? isDense;

  /// Виджет для отображения в поле ввода как подсказка
  final Widget? labelWidget;

  /// Самая ранняя дата, доступная для выбора
  final DateTime? firstDateTime;

  /// Самая поздняя дата, доступная для выбора
  final DateTime? lastDateTime;

  /// Дата с которой будет предложен выбор, если поле равно 0г. или 1754г.
  final DateTime? initialDateTime;

  /// Показывать значек замка при параметре disabled
  final bool showLock;

  /// Поведение label при вводе контента
  final FloatingLabelBehavior? floatingLabelBehavior;

  /// Стиль текста в поле ввода
  final TextStyle? textStyle;

  /// Стиль текста лейбла
  final TextStyle? labelTextStyle;

  /// Заменяет  дефолтный виджет для bool значений на кастомный
  final Widget? boolWidget;

  /// Положение bool элемента относително label или labelWidget
  final BoolBoxPosition? boolBoxPosition;

  /// Параметры отступа для значений внутри NsgInput
  final EdgeInsets? contentPadding;

  /// Виджет для отображения в начале NsgInput
  final Widget? prefix;

  /// Иконка для отображения в конце NsgInput
  final Widget? suffixIcon;

  /// Форматировать отображение времени для входящего виджета
  final String? formatDateTime;

  final Color? trackColor, activeColor, thumbColor;

  final NsgSwitchHorizontalStyle nsgSwitchHorizontalStyle;

  final NsgDataRequestParams Function()? getRequestFilter;

  final List<dynamic> dynamicList;

  ///Стандартные правила автопростановки заглавных букв при вводе текста
  ///Просто транслируется в FormTextField и работает по стандартной логике
  final TextCapitalization textCapitalization;

  ///Режим автозамены. Вкл/Выкл
  final bool autocorrect;

  /// Поле пароля: текст скрыт, справа кнопка «показать/скрыть». Поле всегда
  /// однострочное, автозамена и подсказки клавиатуры выключены, кнопки очистки
  /// нет, [suffixIcon] не показывается.
  final bool password;

  /// Подсказки менеджеру паролей и автозаполнению, например
  /// [AutofillHints.newPassword].
  final Iterable<String>? autofillHints;

  const NsgInput({
    super.key,
    this.countryCodes,
    this.countryCodeInitial,
    this.child,
    this.dynamicList = const [],
    this.nsgSwitchHorizontalStyle = const NsgSwitchHorizontalStyle(),
    this.trackColor,
    this.selectionWidgetType = NsgInputSelectionWidgetType.column,
    this.activeColor,
    this.thumbColor,
    this.autofocus = false,
    this.initialDateTime,
    this.firstDateTime,
    this.lastDateTime,
    this.onKeyEvent,
    this.maxLenght,
    this.validateText = '',
    this.textAlign = TextAlign.left,
    this.labelAlign = Alignment.centerLeft,
    required this.dataItem,
    required this.fieldName,
    this.showDeleteIcon = true,
    this.showLabel,
    this.controller,
    this.selectionController,
    this.updateController,
    this.label = '',
    this.labelColor,
    this.imagesList,
    this.disabled = false,
    this.fontSize,
    this.borderRadius = 15,
    this.margin,
    this.gesture,
    this.hint,
    this.onChanged,
    this.onFocusChanged,
    this.onPressed,
    this.onEditingComplete,
    this.onFieldSubmitted,
    this.maxLines = 1,
    this.minLines = 1,
    //this.height = 50,
    this.widget,
    this.rowWidget,
    this.inputType = NsgInputType.autoselect,
    this.selectionForm = '',
    this.keyboard = TextInputType.text,
    this.mask,
    this.maskType,
    this.itemsToSelect,
    this.enumDropdown = false,
    this.required,
    this.textFormFieldType,
    this.borderColor,
    this.filled,
    this.filledColor,
    this.isDense,
    this.labelWidget,
    this.showLock = true,
    this.floatingLabelBehavior = FloatingLabelBehavior.never,
    this.textStyle,
    this.labelTextStyle,
    this.boolWidget,
    this.boolBoxPosition = BoolBoxPosition.end,
    this.contentPadding,
    this.prefix,
    this.suffixIcon,
    this.formatDateTime,
    this.getRequestFilter,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.password = false,
    this.autofillHints,
  });

  @override
  State<NsgInput> createState() => _NsgInputState();

  // if (dynamicList.isNotEmpty && !kIsWeb && (Platform.isIOS || Platform.isAndroid)) {
  NsgInputType selectInputType() {
    if (dynamicList.isNotEmpty) {
      return NsgInputType.dynamicList;
    }
    if (inputType == NsgInputType.autoselect) {
      //Если не выбран, задаем его автоматически, исходя из типа данных fieldName
      if (dataItem.getField(fieldName) is NsgDataReferenceField) {
        return NsgInputType.reference;
      } else if (dataItem.getField(fieldName) is NsgDataEnumReferenceField) {
        return NsgInputType.enumReference;
      } else if (dataItem.getField(fieldName) is NsgDataBoolField) {
        return NsgInputType.boolValue;
      } else if (dataItem.getField(fieldName) is NsgDataStringField ||
          dataItem.getField(fieldName) is NsgDataIntField ||
          dataItem.getField(fieldName) is NsgDataDoubleField) {
        return NsgInputType.stringValue;
      } else if (dataItem.getField(fieldName) is NsgDataDateField) {
        return NsgInputType.dateValue;
      } else {
        throw Exception("Не указан тип поля ввода, тип данных неизвестен");
      }
    } else {
      //Если выбран, проверяем на допустимость типа данный fieldName
      if (inputType == NsgInputType.reference) {
        assert(dataItem.getField(fieldName) is NsgDataReferenceField);
      } else if (inputType == NsgInputType.enumReference) {
        assert(dataItem.getField(fieldName) is NsgDataReferenceField);
      } else if (inputType == NsgInputType.boolValue) {
        assert(dataItem.getField(fieldName) is NsgDataBoolField);
      } else if (inputType == NsgInputType.stringValue) {
        assert(dataItem.getField(fieldName) is NsgDataStringField);
      } else if (inputType == NsgInputType.dateValue) {
        assert(dataItem.getField(fieldName) is NsgDataDateField);
      }
      return inputType;
    }
  }
}

class _NsgInputState extends State<NsgInput> {
  final ValueNotifier<bool> _notifier = ValueNotifier(false);
  final ValueNotifier<int> _notifierAll = ValueNotifier(0);
  late double textScaleFactor;
  late double fontSize;
  FocusNode focus = FocusNode();
  late TextInputType? keyboard;
  late NsgInputType inputType;
  NsgBaseController? selectionController;
  bool isFocused = false;
  PhoneInputFormatter phoneFormatter = PhoneInputFormatter();
  bool _disabled = false;
  late TextEditingController textController;
  bool get useSelectionController => inputType == NsgInputType.reference || inputType == NsgInputType.referenceList;
  TextFormFieldType? textFormFieldType;
  bool _ignoreChange = false;
  final GlobalKey _enumAnchorKey = GlobalKey();
  bool _enumDropdownOpen = false;
  static const double _passwordButtonWidth = 40;
  bool _passwordVisible = false;
  bool get _showDeleteIcon => widget.showDeleteIcon && !widget.password;

  bool _isNullOrEmptyDate(dynamic value) {
    return value is! DateTime || NsgDateHelper.isEmptyDate(value);
  }

  void _syncTextControllerValue(String nextText) {
    if (textController.text == nextText) {
      return;
    }

    // Во время активного редактирования не перезаписываем текст из модели,
    // иначе при обычной перестройке экрана (например, из-за клавиатуры)
    // поле может потерять стабильное состояние ввода.
    if (focus.hasFocus && !(widget.enumDropdown && inputType == NsgInputType.enumReference)) {
      return;
    }

    textController.value = textController.value.copyWith(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextText.length),
      composing: TextRange.empty,
    );
  }

  /// Recomputes the effective keyboard because it depends both on widget.keyboard
  /// and on the current field metadata/mask.
  TextInputType? _resolveKeyboard() {
    var resolvedKeyboard = widget.keyboard;
    if (widget.dataItem.getField(widget.fieldName) is NsgDataDoubleField) {
      resolvedKeyboard = TextInputType.number;
    } else if (widget.dataItem.getField(widget.fieldName) is NsgDataIntField) {
      resolvedKeyboard = TextInputType.number;
    } else if (inputType == NsgInputType.stringValue && widget.maskType == NsgInputMaskType.car) {
      resolvedKeyboard = TextInputType.number;
    }
    return resolvedKeyboard;
  }

  /// Resolves the controller for reference fields.
  /// Priority: explicitly passed controller -> referent default controller -> fallback default controller.
  NsgBaseController? _resolveSelectionController() {
    var sc = widget.selectionController;
    if (sc == null) {
      var di = widget.dataItem.getReferentOrNull(widget.fieldName);
      if (di != null) {
        sc = di.defaultController;
      }
    }
    if (sc == null) {
      assert(widget.dataItem.getField(widget.fieldName) is NsgDataBaseReferenceField, widget.fieldName);
      sc = NsgDefaultController(
        dataType: (widget.dataItem.getField(widget.fieldName) as NsgDataBaseReferenceField).referentElementType,
        controllerMode: NsgDataControllerMode(storageType: widget.dataItem.storageType),
      );
    }
    return sc;
  }

  /// Keeps cached state in sync with incoming widget config.
  /// This is required when Flutter reuses the same State during rebuilds.
  void _syncWidgetConfiguration() {
    _disabled = widget.disabled;
    inputType = widget.selectInputType();
    keyboard = _resolveKeyboard();
    textFormFieldType = widget.textFormFieldType ?? nsgtheme.nsgInputOutlineBorderType;
    selectionController = useSelectionController ? _resolveSelectionController() : null;
  }

  @override
  void initState() {
    super.initState();

    focus = FocusNode(onKeyEvent: widget.onKeyEvent);

    textFormFieldType = widget.textFormFieldType ?? nsgtheme.nsgInputOutlineBorderType;
    fontSize = widget.fontSize ?? ControlOptions.instance.sizeM;
    focus.addListener(() {
      if (focus.hasFocus) {
        if (widget.onFocusChanged != null) {
          widget.onFocusChanged!(true);
        }
        // Выделяем текст один раз при получении фокуса, а не при каждом build.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (focus.hasFocus && textController.text.isNotEmpty) {
            textController.selection = TextSelection(baseOffset: 0, extentOffset: textController.text.length);
          }
        });
        _notifierAll.value++;
      } else {
        if (widget.onFocusChanged != null) {
          widget.onFocusChanged!(false);
        }
        _notifierAll.value++;
      }

      if (!focus.hasFocus && widget.onEditingComplete != null) {
        widget.onEditingComplete!(widget.dataItem, widget.fieldName);
      }
    });
    //Проверяем, выбран ли тип инпута пользователем
    textController = TextEditingController();
    _syncWidgetConfiguration();

    textController.addListener(() {
      if (textController.text == '') {
        _notifier.value = true;
      } else {
        _notifier.value = false;
      }

      if (_ignoreChange) return;

      /// Заменяем в Double запятую на точку, удаляем всё, кроме цифр
      if (widget.dataItem.getField(widget.fieldName) is NsgDataDoubleField) {
        var start = textController.selection.start;
        var end = textController.selection.end;
        String text = textController.text;
        text = text.replaceAll(',', '.');
        text = text.replaceAll(RegExp('[^0-9.-]'), '');
        // После фильтрации текст может стать короче исходного, тогда сохранённый
        // offset выходит за границы и TextSelection бросает
        // "FlutterError: invalid text selection" (GT-451 / fb-diary#486).
        // Зажимаем offset в границы — как уже сделано в ветке car-plate ниже.
        if (start > text.length) {
          start = text.length;
          end = start;
        }
        widget.dataItem.setFieldValue(widget.fieldName, text);
        _ignoreChange = true;
        try {
          if (textController.text != text) {
            textController.text = text;
            if (start != -1 && end != -1) {
              textController.selection = TextSelection(baseOffset: start, extentOffset: end);
            }
          }
        } finally {
          _ignoreChange = false;
        }
      } else if (inputType == NsgInputType.stringValue) {
        if (widget.maskType == NsgInputMaskType.car) {
          var start = textController.selection.start;
          var end = textController.selection.end;
          String text = textController.text.toUpperCase();
          text = text.replaceAll(RegExp('[^0-9АВЕКМНОРСТУХABEKMHOPCTYX]'), '');
          if (start > text.length) {
            start = text.length;
            end = start;
          }
          widget.dataItem.setFieldValue(widget.fieldName, text);
          _ignoreChange = true;
          try {
            textController.text = text;
            if (start != -1 && end != -1) {
              textController.selection = TextSelection(baseOffset: start, extentOffset: end);
            }
          } finally {
            _ignoreChange = false;
          }
        }
        // Заменяем в текстовом поле все символы переноса строки на унифицированные, иначе, в Windows текст может отрисовываться очень долго
        var newTextValue = textController.value.text.replaceAll('\r\n', '\n');
        widget.dataItem.setFieldValue(widget.fieldName, newTextValue);
      }
    });

    if (widget.controller != null && widget.controller!.readOnly == true) {
      //_disabled = true;
    }
  }

  @override
  void didUpdateWidget(NsgInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Открытый пароль относится только к тому значению, для которого нажали
    // «показать».
    if (!identical(oldWidget.dataItem, widget.dataItem) || oldWidget.fieldName != widget.fieldName) {
      _passwordVisible = false;
    }
    _syncWidgetConfiguration();
  }

  @override
  void dispose() {
    _notifier.dispose();
    textController.dispose();
    focus.removeListener(() {});
    focus.dispose();

    super.dispose();
  }

  UnderlineInputBorder errorUnderlineBorder = UnderlineInputBorder(
    borderSide: BorderSide(color: ControlOptions.instance.colorError),
    borderRadius: BorderRadius.zero,
  );
  UnderlineInputBorder focusedUnderlineBorder = UnderlineInputBorder(
    borderSide: BorderSide(color: ControlOptions.instance.colorMain),
    borderRadius: BorderRadius.zero,
  );

  /* --------------------------------------------------------------------- BUILD -------------------------------------------------------------------- */
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _notifierAll,
      builder: (context, value, child) {
        final inputTheme = Theme.of(context).extension<NsgInputTheme>();
        final borderColor = widget.borderColor ?? inputTheme?.borderColor ?? nsgtheme.nsgInputBorderColor;
        final labelColor = widget.labelColor ?? inputTheme?.labelColor ?? nsgtheme.nsgInputColorLabel;
        final textColor = inputTheme?.textColor ?? nsgtheme.nsgInputTextColor;
        final hintColor = inputTheme?.hintColor ?? nsgtheme.nsgInputHintColor;
        final focusedUnderline = inputTheme?.focusedBorderColor == null
            ? focusedUnderlineBorder
            : focusedUnderlineBorder.copyWith(
                borderSide: focusedUnderlineBorder.borderSide.copyWith(color: inputTheme!.focusedBorderColor),
              );
        //textScaleFactor = MediaQuery.of(context).textScaleFactor;

        var fieldValue = widget.dataItem.getFieldValue(widget.fieldName);
        if (widget.dataItem.isReferenceField(widget.fieldName)) {
          if (fieldValue is List) {
            //ReferentListField
            List listValue = fieldValue;
            fieldValue = '';
            for (var v in listValue) {
              fieldValue += (fieldValue == '' ? '' : ', ') + v.toString();
            }
          } else {
            var refItem = widget.dataItem.getReferentOrNull(widget.fieldName);
            fieldValue = refItem == null ? '' : refItem.toString();
          }
        }
        if (inputType == NsgInputType.dateValue) {
          if (_isNullOrEmptyDate(fieldValue)) {
            //Убрал это, зачем вообще присваивать в текст значение лейбла?
            //textController.text = widget.label;
            _syncTextControllerValue('');
          } else {
            _syncTextControllerValue(
              NsgDateFormat.dateFormat(fieldValue, format: widget.formatDateTime, locale: Localizations.localeOf(context).languageCode),
            );
          }
        } else {
          _syncTextControllerValue(fieldValue.toString());
        }
        if (inputType == NsgInputType.boolValue) {
          return _buildBoolWidget(fieldValue);
        }

        int? maxLength;
        if (widget.maxLenght != null) {
          maxLength = widget.maxLenght;
        } else {
          if (widget.dataItem.getField(widget.fieldName) is NsgDataStringField) {
            maxLength = (widget.dataItem.getField(widget.fieldName) as NsgDataStringField).maxLength;
            if (maxLength == 0) {
              maxLength = null;
            }
          }
        }

        // Выделение всего текста при получении фокуса делается один раз
        // в слушателе focus.addListener, а не на каждый build.
        // Раньше здесь при каждом rebuild (например, из-за клавиатуры)
        // сбрасывался курсор, что приводило к потере позиции ввода.
        return Container(
          //key: widget.key ?? GlobalKey(),
          margin: widget.margin ?? nsgtheme.nsgInputMargin,
          child:
              widget.widget ??
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.showLabel ?? nsgtheme.nsgInputShowLabel)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        maxLines: 1,
                        focus.hasFocus || textController.text != '' || nsgtheme.nsgInputHintAlwaysOnTop == true
                            ? (widget.required ?? widget.dataItem.isFieldRequired(widget.fieldName))
                                  ? '${widget.label} *'
                                  : widget.label
                            : ' ',
                        style:
                            widget.labelTextStyle ??
                            TextStyle(fontSize: ControlOptions.instance.sizeS, color: labelColor),
                      ),
                    ),
                  _gestureWrap(
                    clearIcon: fieldValue.toString() != '',
                    interactiveWidget: Container(
                      //padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                      alignment: Alignment.center,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          inputType == NsgInputType.phoneCode
                              ? _NsgPhoneCodeField(
                                  key: ObjectKey(widget.dataItem),
                                  iso: fieldValue.toString(),
                                  initialIso: widget.countryCodeInitial,
                                  countries: getPhoneCountryDataByCountryCodes() ?? PhoneCodes.getAllCountryDatas(),
                                  enabled: !_disabled,
                                  showClear: widget.showDeleteIcon,
                                  focusNode: focus,
                                  label: widget.label,
                                  onChanged: (iso) {
                                    textController.text = iso;
                                    widget.dataItem.setFieldValue(widget.fieldName, iso);
                                    widget.onChanged?.call(widget.dataItem);
                                    _notifierAll.value++;
                                  },
                                  onComplete: () => widget.onEditingComplete?.call(widget.dataItem, widget.fieldName),
                                  onSubmitted: (_) => widget.onFieldSubmitted?.call(widget.dataItem, widget.fieldName),
                                  decoration: InputDecoration(
                                    hintText: widget.hint,
                                    suffixIcon: widget.suffixIcon,
                                    floatingLabelBehavior: widget.floatingLabelBehavior,
                                    contentPadding: getContentPaddingPhoneCode(),
                                    isDense: widget.isDense ?? true,
                                    filled: widget.filled ?? nsgtheme.nsgInputFilled,
                                    fillColor: widget.filledColor ?? nsgtheme.nsgInputColorFilled,
                                    border: textFormFieldType == TextFormFieldType.outlineInputBorder
                                        ? defaultOutlineBorder(color: borderColor, borderRadius: widget.borderRadius)
                                        : defaultUnderlineBorder(color: borderColor),
                                    focusedBorder: textFormFieldType == TextFormFieldType.outlineInputBorder
                                        ? focusedOutlineBorder(borderRadius: widget.borderRadius, color: inputTheme?.focusedBorderColor)
                                        : focusedUnderline,
                                    enabledBorder: textFormFieldType == TextFormFieldType.outlineInputBorder
                                        ? defaultOutlineBorder(color: borderColor, borderRadius: widget.borderRadius)
                                        : defaultUnderlineBorder(color: borderColor),
                                    errorBorder: textFormFieldType == TextFormFieldType.outlineInputBorder
                                        ? errorOutlineBorder(borderRadius: widget.borderRadius)
                                        : errorUnderlineBorder,
                                    disabledBorder: textFormFieldType == TextFormFieldType.outlineInputBorder
                                        ? defaultOutlineBorder(color: borderColor, borderRadius: widget.borderRadius)
                                        : defaultUnderlineBorder(color: borderColor),
                                    focusedErrorBorder: textFormFieldType == TextFormFieldType.outlineInputBorder
                                        ? errorOutlineBorder(borderRadius: widget.borderRadius)
                                        : errorUnderlineBorder,
                                  ),
                                  style: widget.textStyle ?? TextStyle(color: textColor, fontSize: fontSize),
                                )
                              : TextFormField(
                                  textCapitalization: widget.password ? TextCapitalization.none : widget.textCapitalization,
                                  autocorrect: widget.autocorrect && !widget.password,
                                  enableSuggestions: !widget.password,
                                  obscureText: widget.password && !_passwordVisible,
                                  autofillHints: widget.autofillHints,
                                  controller: textController,
                                  inputFormatters: widget.maskType == NsgInputMaskType.phone
                                      ? [phoneFormatter]
                                      : widget.mask != null
                                      ? [MaskTextInputFormatter(initialText: fieldValue.toString(), mask: widget.mask)]
                                      : null,
                                  maxLength: maxLength,
                                  autofocus: widget.autofocus,
                                  focusNode: focus,
                                  maxLines: widget.password ? 1 : widget.maxLines,
                                  minLines: widget.password ? 1 : widget.minLines,
                                  textInputAction: keyboard == TextInputType.multiline ? TextInputAction.newline : TextInputAction.next,
                                  keyboardType: keyboard,
                                  cursorColor: ControlOptions.instance.colorText,
                                  decoration: InputDecoration(
                                    suffixIcon: widget.password ? null : widget.suffixIcon,
                                    floatingLabelBehavior: widget.floatingLabelBehavior,
                                    //label: widget.labelWidget,
                                    prefix: prefix(),
                                    counterText: "",
                                    contentPadding: widget.password ? _passwordPadding() : getContentPadding(),
                                    isDense: widget.isDense ?? true,
                                    filled: widget.filled ?? nsgtheme.nsgInputFilled,
                                    fillColor: widget.filledColor ?? nsgtheme.nsgInputColorFilled,
                                    border: textFormFieldType == TextFormFieldType.outlineInputBorder
                                        ? defaultOutlineBorder(color: borderColor, borderRadius: widget.borderRadius)
                                        : defaultUnderlineBorder(color: borderColor),
                                    focusedBorder: textFormFieldType == TextFormFieldType.outlineInputBorder
                                        ? focusedOutlineBorder(borderRadius: widget.borderRadius, color: inputTheme?.focusedBorderColor)
                                        : focusedUnderline,
                                    enabledBorder: textFormFieldType == TextFormFieldType.outlineInputBorder
                                        ? defaultOutlineBorder(color: borderColor, borderRadius: widget.borderRadius)
                                        : defaultUnderlineBorder(color: borderColor),
                                    errorBorder: textFormFieldType == TextFormFieldType.outlineInputBorder
                                        ? errorOutlineBorder(borderRadius: widget.borderRadius)
                                        : errorUnderlineBorder,
                                    disabledBorder: textFormFieldType == TextFormFieldType.outlineInputBorder
                                        ? defaultOutlineBorder(color: borderColor, borderRadius: widget.borderRadius)
                                        : defaultUnderlineBorder(color: borderColor),
                                    focusedErrorBorder: textFormFieldType == TextFormFieldType.outlineInputBorder
                                        ? errorOutlineBorder(borderRadius: widget.borderRadius)
                                        : errorUnderlineBorder,
                                  ),
                                  onFieldSubmitted: (s) {
                                    if (widget.onFieldSubmitted != null) {
                                      widget.onFieldSubmitted!(widget.dataItem, widget.fieldName);
                                    }
                                  },

                                  // onFieldSubmitted: (value) {
                                  //   print("AAA");
                                  // },
                                  // onFieldSubmitted: (string) {
                                  //   if (widget.onEditingComplete != null) {
                                  //     widget.onEditingComplete!(widget.dataItem, widget.fieldName);
                                  //   }
                                  // },
                                  onEditingComplete: () {
                                    if (keyboard != TextInputType.multiline) {
                                      if (widget.onEditingComplete != null) {
                                        widget.onEditingComplete!(widget.dataItem, widget.fieldName);
                                      }

                                      Future.delayed(const Duration(milliseconds: 10), () {
                                        if (context.mounted) {
                                          FocusScope.of(context).unfocus();
                                        }
                                      });
                                    }
                                    focus.unfocus();
                                    if (widget.onFocusChanged != null) {
                                      widget.onFocusChanged!(false);
                                    }
                                  },
                                  onChanged: (value) {
                                    if (widget.onChanged != null) {
                                      widget.onChanged!(widget.dataItem);
                                    }
                                  },
                                  textAlign: widget.textAlign,
                                  style: widget.textStyle ?? TextStyle(color: textColor, fontSize: fontSize),
                                  readOnly: _disabled,
                                ),
                          if (!nsgtheme.nsgInputHintHidden && (!focus.hasFocus && textController.text == ''))
                            IgnorePointer(
                              child: Align(
                                alignment: widget.labelAlign,
                                child: Padding(
                                  padding: getHintPadding(),
                                  child: widget.hint != null
                                      ? Text(
                                          widget.hint!,
                                          style: TextStyle(fontSize: ControlOptions.instance.sizeM, color: hintColor),
                                        )
                                      : widget.labelWidget ??
                                            Text(
                                              (widget.required ?? widget.dataItem.isFieldRequired(widget.fieldName)) ? '${widget.label} *' : widget.label,
                                              style:
                                                  widget.labelTextStyle ??
                                                  TextStyle(fontSize: ControlOptions.instance.sizeM, color: hintColor),
                                            ),
                                ),
                              ),
                            ),
                          if (inputType != NsgInputType.phoneCode && widget.hint != null && focus.hasFocus && textController.text == '')
                            ValueListenableBuilder(
                              valueListenable: _notifier,
                              builder: (BuildContext context, bool val, Widget? child) {
                                if (_notifier.value == true) {
                                  return Align(
                                    alignment: Alignment.centerLeft,
                                    child: Padding(
                                      padding: getHintPadding(),
                                      child: Text(
                                        widget.hint!,
                                        style: TextStyle(fontSize: ControlOptions.instance.sizeM, color: hintColor),
                                      ),
                                    ),
                                  );
                                } else {
                                  return const SizedBox();
                                }
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (getValidateText() != '')
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        getValidateText(),
                        style: TextStyle(fontSize: ControlOptions.instance.sizeS, color: ControlOptions.instance.colorError),
                      ),
                    ),
                ],
              ),
        );
      },
    );
  }

  List<PhoneCountryData>? getPhoneCountryDataByCountryCodes() {
    if (widget.countryCodes == null) {
      return null;
    } else {
      List<PhoneCountryData> list = [];
      for (var countryCode in widget.countryCodes!) {
        if (PhoneCodes.getPhoneCountryDataByCountryCode(countryCode) != null) {
          list.add(PhoneCodes.getPhoneCountryDataByCountryCode(countryCode)!);
        }
      }
      return list;
    }
  }

  Widget? prefix() {
    if (widget.prefix != null) {
      return widget.prefix!;
    }
    return !_disabled
        ? null
        : widget.showLock
        ? widget.prefix ??
              Padding(
                padding: const EdgeInsets.only(right: 3.0),
                child: Icon(Icons.lock, size: 12, color: ControlOptions.instance.colorMain),
              )
        : null;
  }

  String getValidateText() {
    if (widget.controller != null && widget.controller!.fieldsWithError.isNotEmpty && widget.controller!.fieldsWithError[widget.fieldName] != null) {
      return widget.controller!.fieldsWithError[widget.fieldName]!;
    } else {
      return widget.validateText;
    }
  }

  EdgeInsets getHintPadding() {
    if (widget.contentPadding != null) {
      return widget.contentPadding != null
          ? widget.contentPadding! //.subtract(const EdgeInsets.symmetric(vertical: 4)).resolve(TextDirection.ltr)
          : EdgeInsets.zero;
    } else {
      return nsgtheme.nsgInputContentPadding
          .subtract(EdgeInsets.only(top: nsgtheme.nsgInputContentPadding.top, bottom: nsgtheme.nsgInputContentPadding.bottom))
          .resolve(TextDirection.ltr);
    }
  }

  EdgeInsets getContentPadding() {
    if (widget.contentPadding != null) {
      return widget.contentPadding!;
    } else {
      EdgeInsets padding = nsgtheme.nsgInputContentPadding
          .subtract(
            EdgeInsets.fromLTRB(
              0,
              4,
              !_showDeleteIcon
                  ? 0
                  : useSelectionController
                  ? -15
                  : -15,
              4,
            ),
          )
          .resolve(TextDirection.ltr);
      return padding;
    }
  }

  /// Место справа под кнопку «показать».
  EdgeInsets _passwordPadding() {
    final padding = getContentPadding();
    return padding.right < _passwordButtonWidth ? padding.copyWith(right: _passwordButtonWidth) : padding;
  }

  EdgeInsets getContentPaddingPhoneCode() {
    if (widget.contentPadding != null) {
      return widget.contentPadding!;
    } else {
      EdgeInsets padding = nsgtheme.nsgInputContentPadding.subtract(EdgeInsets.fromLTRB(0, 7, 10, 7)).resolve(TextDirection.ltr);
      return padding;
    }
  }

  /// Оборачивание disabled текстового поля, чтобы обработать нажатие на него
  ///
  /// NSG-SOFT/futbolista-tasks#2437. Раньше форма дерева зависела от [clearIcon]:
  /// у пустого поля корнем был GestureDetector, у непустого — Stack из
  /// [_addClearIcon]. На первом же ребилде после ввода первого символа тип
  /// корневого виджета менялся, `Widget.canUpdate` давал false, и поддерево с
  /// TextFormField демонтировалось вместе с фокусом — Android закрывал
  /// клавиатуру посреди набора.
  ///
  /// Поэтому обёртка теперь постоянная, а [clearIcon] управляет только
  /// видимостью самой иконки. Отступ под неё и так резервировался по
  /// `widget.showDeleteIcon` (см. getContentPadding), поэтому раскладка не
  /// меняется.
  Widget _gestureWrap({required Widget interactiveWidget, required bool clearIcon}) {
    if (inputType == NsgInputType.stringValue && widget.onPressed == null) {
      // Оборачиваем в GestureDetector для активации фокуса при клике на любую область
      return _addClearIcon(
        GestureDetector(
          onTap: () {
            if (!_disabled) {
              focus.requestFocus();
            }
          },
          child: AbsorbPointer(absorbing: false, child: interactiveWidget),
        ),
        showIcon: clearIcon,
      );
    } else {
      if (inputType == NsgInputType.phoneCode) {
        return interactiveWidget;
      }
      return _addClearIcon(
        InkWell(
          key: _enumAnchorKey,
          canRequestFocus: !(widget.enumDropdown && inputType == NsgInputType.enumReference),
          onTap: _onPressed,
          child: AbsorbPointer(child: interactiveWidget),
        ),
        showIcon: clearIcon,
      );
    }
  }

  Widget _passwordButton(Color color) => IconButton(
    tooltip: nsgControlsText(context, (l) => _passwordVisible ? l.hide_password : l.show_password),
    onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints(),
    style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
    icon: Icon(_passwordVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 20, color: color),
  );

  /// Оборачиваем Stack и добавляем иконку "очистить поле"
  ///
  /// Stack строится всегда — форма дерева не должна зависеть от того, пустое
  /// поле или нет (#2437). [showIcon] гасит только саму иконку.
  Widget _addClearIcon(Widget child, {required bool showIcon}) {
    final clearColor = Theme.of(context).extension<NsgInputTheme>()?.clearIconColor;
    return Stack(
      alignment: Alignment.centerRight,
      children: [
        child,
        // Поверх поля, а не в suffixIcon: там кнопка делала поле выше соседних.
        // TextFieldTapRegion: нажатие мышью не снимает фокус с поля.
        if (widget.password)
          Positioned(
            top: 0,
            bottom: 0,
            right: 0,
            width: _passwordButtonWidth,
            child: TextFieldTapRegion(child: _passwordButton(clearColor ?? nsgtheme.nsginputCloseIconColor)),
          ),
        if (showIcon && !_disabled && _showDeleteIcon)
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                final clearedValue = inputType == NsgInputType.dateValue ? NsgDateHelper.minDate : widget.dataItem.getField(widget.fieldName).defaultValue;
                widget.dataItem.setFieldValue(widget.fieldName, clearedValue);
                textController.text = inputType == NsgInputType.dateValue && _isNullOrEmptyDate(clearedValue) ? '' : clearedValue.toString();
                textController.selection = TextSelection(baseOffset: 0, extentOffset: textController.text.length);
                Future.delayed(const Duration(milliseconds: 10), () {
                  if (context.mounted) {
                    // ignore: use_build_context_synchronously
                    FocusScope.of(context).requestFocus(focus);
                    if (widget.onEditingComplete != null) {
                      widget.onEditingComplete!(widget.dataItem, widget.fieldName);
                    }
                    if (widget.onChanged != null) {
                      widget.onChanged!(widget.dataItem);
                    }
                  }
                });
                _notifierAll.value++;
              },
              child: HoverWidget(
                hoverChild: Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: Icon(Icons.close_outlined, color: clearColor ?? nsgtheme.nsginputCloseIconColor, size: 16),
                ),
                onHover: (PointerEnterEvent event) {},
                child: Padding(
                  padding: const EdgeInsets.all(5.0),
                  child: Icon(Icons.close_outlined, color: clearColor ?? nsgtheme.nsginputCloseIconColorHover, size: 16),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _showEnumDropdown(NsgEnum selected, List<NsgDataItem> items) async {
    if (_enumDropdownOpen || items.isEmpty) return;
    final anchor = _enumAnchorKey.currentContext?.findRenderObject();
    final overlay = Navigator.of(context).overlay?.context.findRenderObject();
    if (anchor is! RenderBox || overlay is! RenderBox) return;
    final source = widget.dataItem;
    final fieldName = widget.fieldName;
    final onChanged = widget.onChanged;
    final onEditingComplete = widget.onEditingComplete;
    final onFocusChanged = widget.onFocusChanged;
    // Capture geometry while the anchor is active. The editor may replace the
    // input (and its GlobalKey) while the popup route is still being laid out.
    final anchorOffset = anchor.localToGlobal(Offset.zero, ancestor: overlay);
    final anchorHeight = anchor.size.height;
    final dropdownBorder = defaultOutlineBorder(
      color: widget.borderColor ?? nsgtheme.nsgInputBorderColor,
      borderRadius: widget.borderRadius,
    );
    final overlaySize = overlay.size;
    final menuFocus = List.generate(items.length, (_) => FocusNode());
    final selectedIndex = items.indexWhere((item) => item == selected);
    var highlightedIndex = selectedIndex < 0 ? 0 : selectedIndex;
    final width = anchor.size.width.clamp(0.0, overlay.size.width);
    _enumDropdownOpen = true;
    widget.onFocusChanged?.call(true);
    try {
      final choice = await showMenu<NsgDataItem>(
        context: context,
        requestFocus: true,
        position: RelativeRect.fromRect(
          Rect.fromLTWH(anchorOffset.dx, anchorOffset.dy + anchorHeight - dropdownBorder.borderSide.width, width, 0),
          Offset.zero & overlaySize,
        ),
        constraints: BoxConstraints(minWidth: width, maxWidth: width),
        menuPadding: EdgeInsets.zero,
        color: Color.alphaBlend(nsgtheme.nsgInputDynamicListBackColor, nsgtheme.colorMainBack),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          side: dropdownBorder.borderSide,
        ),
        clipBehavior: Clip.antiAlias,
        items: [for (final (index, item) in items.indexed)
          PopupMenuItem<NsgDataItem>(
            value: item,
            height: 32,
            padding: EdgeInsets.zero,
            child: StatefulBuilder(builder: (rowContext, updateRow) => Focus(
              focusNode: menuFocus[index],
              autofocus: index == highlightedIndex,
              onFocusChange: (focused) {
                if (focused) {
                  highlightedIndex = index;
                }
                updateRow(() {});
              },
              onKeyEvent: (node, event) {
                if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
                final key = event.logicalKey;
                if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.arrowUp) {
                  final next = (index + (key == LogicalKeyboardKey.arrowDown ? 1 : -1)).clamp(0, items.length - 1);
                  menuFocus[next].requestFocus();
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    final target = menuFocus[next].context;
                    if (target != null && target.mounted) {
                      Scrollable.ensureVisible(target, alignment: 0.5);
                    }
                  });
                  return KeyEventResult.handled;
                }
                if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
                  Navigator.of(rowContext).pop(item);
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              color: index == highlightedIndex ? nsgtheme.nsgInputDynamicListBackSelectedColor : nsgtheme.nsgInputDynamicListBackColor,
              alignment: Alignment.center,
              child: widget.rowWidget?.call(item, item == selected) ?? Text(
                item.toString(),
                style: TextStyle(
                  color: index == highlightedIndex ? nsgtheme.nsgInputDynamicListTextSelectedColor : nsgtheme.nsgInputDynamicListTextColor,
                  fontSize: fontSize,
                ),
              ),
            ))),
          ),
        ],
      );
      if (choice == null || widget.disabled || (mounted && (!identical(source, widget.dataItem) || fieldName != widget.fieldName))) return;
      source.setFieldValue(fieldName, choice);
      if (mounted) _notifierAll.value++;
      if (onChanged != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          onChanged(source);
        });
      }
      onEditingComplete?.call(source, fieldName);
    } finally {
      for (final node in menuFocus) {
        node.dispose();
      }
      _enumDropdownOpen = false;
      onFocusChanged?.call(false);
    }
  }

  void _onPressed() {
    if (_disabled) {
      return;
    }
    if (widget.onPressed != null) {
      widget.onPressed!();
      return;
    }
    var filter = widget.getRequestFilter == null ? null : widget.getRequestFilter!();
    if (inputType == NsgInputType.dynamicList) {
      var field = widget.dataItem.getField(widget.fieldName);

      var value = field is NsgDataReferenceField ? widget.dataItem.getReferent(widget.fieldName) : widget.dataItem.getFieldValue(widget.fieldName);
      int initItem = widget.dynamicList.indexOf(value);
      int countItem = initItem;
      // for (var item in widget.dynamicList) {
      //   list.add(
      //     Text(
      //       item.toString(),
      //       style: TextStyle(color: nsgtheme.nsgInputDynamicListTextColor),
      //     ),
      //   );
      // }
      var selectedElement = value;
      ScrollController scrollController = ScrollController();
      showDialog(
        context: context,
        builder: (_) {
          // Для Desktop/Web ветки список рисуется в SingleChildScrollView и не позиционируется автоматически.
          // Поэтому после построения прокручиваем к текущему значению (если оно есть в списке).
          if (initItem >= 0) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!scrollController.hasClients) return;
              // Высота элемента в dynamicListWidget() = 50.
              final double target = initItem * 50.0;
              final double clamped = target.clamp(0.0, scrollController.position.maxScrollExtent);
              if ((scrollController.offset - clamped).abs() > 0.5) {
                scrollController.jumpTo(clamped);
              }
            });
          }

          Widget dynamicListWidget() {
            return StatefulBuilder(
              builder: (context, update) {
                List<Widget> list = [];
                for (var element in widget.dynamicList) {
                  list.add(
                    InkWell(
                      onTap: () {
                        selectedElement = element;
                        update(() {});
                      },
                      child: Container(
                        //key: GlobalKey(),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        color: element == selectedElement ? nsgtheme.nsgInputDynamicListBackSelectedColor : nsgtheme.nsgInputDynamicListBackColor,
                        height: 50,
                        child: Center(
                          child: Text(
                            element.toString(),
                            style: TextStyle(
                              fontWeight: element == selectedElement ? FontWeight.w600 : FontWeight.w400,
                              color: element == selectedElement ? nsgtheme.nsgInputDynamicListTextSelectedColor : nsgtheme.nsgInputDynamicListTextColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.only(right: 20),
                  child: Column(children: list),
                );
              },
            );
          }

          List<Widget> dynamicListWidgets() {
            List<Widget> list = [];
            for (var element in widget.dynamicList) {
              // ignore: sized_box_for_whitespace
              list.add(
                // ignore: sized_box_for_whitespace
                Container(
                  width: 300,
                  //color: element == selectedElement ? nsgtheme.colorPrimary : Colors.transparent,
                  height: 50,
                  child: Center(
                    child: Text(
                      element.toString(),
                      style: TextStyle(
                        fontWeight: element == selectedElement ? FontWeight.w600 : FontWeight.w200,
                        //color: element == selectedElement ? nsgtheme.nsgInputDynamicListTextSelectedColor : nsgtheme.nsgInputDynamicListTextColor),
                        color: nsgtheme.nsgInputDynamicListTextColor,
                      ),
                    ),
                  ),
                ),
              );
            }
            return list;
          }

          return nsgBackDrop(
            child: kIsWeb || !(Platform.isAndroid || Platform.isIOS)
                // Если Веб и (не андроид и не иос)
                ? NsgPopUp(
                    width: 300,
                    onConfirm: () {
                      countItem = widget.dynamicList.indexOf(selectedElement);
                      if (countItem < 0) return;
                      textController.text = widget.dynamicList[countItem].toString();
                      widget.dataItem.setFieldValue(widget.fieldName, widget.dynamicList[countItem]);
                      _notifierAll.value++;
                      if (widget.onEditingComplete != null) {
                        widget.onEditingComplete!(widget.dataItem, widget.fieldName);
                      }
                    },
                    title: widget.label,
                    // ignore: sized_box_for_whitespace
                    contentTop: Container(
                      constraints: BoxConstraints(maxHeight: 300),
                      child: RawScrollbar(
                        minOverscrollLength: 100,
                        minThumbLength: 100,
                        thickness: 16,
                        trackBorderColor: nsgtheme.colorSecondary,
                        trackColor: nsgtheme.colorSecondary,
                        thumbColor: nsgtheme.colorPrimary,
                        radius: const Radius.circular(0),
                        thumbVisibility: true,
                        trackVisibility: true,
                        controller: scrollController,
                        child: SingleChildScrollView(controller: scrollController, child: dynamicListWidget()),
                      ),
                    ),
                  )
                : NsgPopUp(
                    width: 300,
                    onConfirm: () {
                      countItem = widget.dynamicList.indexOf(selectedElement);
                      if (countItem < 0) return;
                      textController.text = widget.dynamicList[countItem].toString();
                      widget.dataItem.setFieldValue(widget.fieldName, widget.dynamicList[countItem]);
                      if (widget.onEditingComplete != null) {
                        widget.onEditingComplete!(widget.dataItem, widget.fieldName);
                      }
                      _notifierAll.value++;
                    },
                    title: widget.label,
                    contentTop: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      constraints: BoxConstraints(maxHeight: 300),
                      child: StatefulBuilder(
                        builder: (context, update) {
                          return CupertinoPicker(
                            // selectionOverlay: CupertinoPickerDefaultSelectionOverlay(
                            //   background: nsgtheme.colorPrimary.withAlpha(50),
                            // ),
                            backgroundColor: Colors.transparent,
                            itemExtent: 30,
                            onSelectedItemChanged: (value) {
                              countItem = value;
                              selectedElement = widget.dynamicList[countItem];
                              update(() {});
                            },
                            scrollController: FixedExtentScrollController(
                              initialItem: widget.dynamicList.indexOf(
                                widget.dataItem.getField(widget.fieldName) is NsgDataReferenceField
                                    ? widget.dataItem.getReferent(widget.fieldName)
                                    : widget.dataItem.getFieldValue(widget.fieldName),
                              ),
                            ),
                            children: dynamicListWidgets(),
                          );
                        },
                      ),
                    ),
                  ),
          );
        },
      );
    } else if (inputType == NsgInputType.reference) {
      if (selectionController == null) {
        var sc = widget.selectionController;
        if (sc == null) {
          var di = widget.dataItem.getReferentOrNull(widget.fieldName);
          if (di != null) {
            sc = di.defaultController;
          }
        }
        if (sc == null) {
          assert(widget.dataItem.getField(widget.fieldName) is NsgDataBaseReferenceField, widget.fieldName);
          sc = NsgDefaultController(
            dataType: (widget.dataItem.getField(widget.fieldName) as NsgDataBaseReferenceField).referentElementType,
            controllerMode: NsgDataControllerMode(storageType: widget.dataItem.storageType),
          );
        }
        selectionController = sc;
      }
      selectionController!.selectedItem = widget.dataItem.getReferent(widget.fieldName);
      //Зенков 27.12.2022 Вызывается в form.selectFromArray
      //Перенес вызов ниже в случае передачи пользовательской формы
      //selectionController!.refreshData();
      if (widget.selectionForm == '') {
        //Если формы для выбора не задана: вызываем форму подбора по умолчанию
        var form = NsgSelection(widgetType: widget.selectionWidgetType, inputType: inputType, controller: selectionController, rowWidget: widget.rowWidget);
        form.selectFromArray(
          widget.label,
          (item) {
            widget.dataItem.setFieldValue(widget.fieldName, item);
            if (widget.onChanged != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) => widget.onChanged!(widget.dataItem));
            }
            if (widget.onFocusChanged != null) {
              widget.onFocusChanged!(false);
            }
            if (widget.onEditingComplete != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) => widget.onEditingComplete!(widget.dataItem, widget.fieldName));
            }
            if (widget.controller != null) {
              widget.controller!.sendNotify();
            } else {
              //Navigator.pop(context);
              _notifierAll.value++;
            }
            return;
          },
          context: context,
          filter: filter,
        );
      } else {
        //Иначе - вызываем переданную форму для подбора
        //Если формы для выбора не задана: вызываем форму подбора по умолчанию

        selectionController!.refreshData(filter: filter);
        selectionController!.regime = NsgControllerRegime.selection;
        selectionController!.onSelected = (item) {
          Get.back();
          selectionController!.regime = NsgControllerRegime.view;
          selectionController!.onSelected = null;
          widget.dataItem.setFieldValue(widget.fieldName, item);
          if (widget.onChanged != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) => widget.onChanged!(widget.dataItem));
          }
          if (widget.onEditingComplete != null) {
            widget.onEditingComplete!(widget.dataItem, widget.fieldName);
          }
          if (mounted) {
            _notifierAll.value++;
          }
        };
        Get.toNamed(widget.selectionForm, arguments: selectionController);
      }
    } else if (inputType == NsgInputType.enumReference) {
      var enumItem = widget.dataItem.getReferent(widget.fieldName) as NsgEnum;
      var itemsArray = widget.itemsToSelect ?? enumItem.getAll();
      if (widget.enumDropdown) {
        _showEnumDropdown(enumItem, itemsArray);
        return;
      }
      var form = NsgSelection(
        widgetType: widget.selectionWidgetType,
        allValues: itemsArray,
        selectedElement: enumItem,
        rowWidget: widget.rowWidget,
        inputType: NsgInputType.enumReference,
      );
      form.selectFromArray(
        widget.label,
        (item) {
          widget.dataItem.setFieldValue(widget.fieldName, item);
          if (widget.onChanged != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) => widget.onChanged!(widget.dataItem));
          }
          if (widget.onFocusChanged != null) {
            widget.onFocusChanged!(false);
          }
          if (widget.onEditingComplete != null) {
            widget.onEditingComplete!(widget.dataItem, widget.fieldName);
          }
          _notifierAll.value++;
          return null;
        },
        context: context,
        filter: filter,
      );
    } else if (inputType == NsgInputType.referenceList) {
      var form = NsgMultiSelection(controller: selectionController!);
      form.selectedItems = (widget.dataItem[widget.fieldName] as List).cast<NsgDataItem>();
      selectionController!.refreshData(filter: filter);
      if (widget.selectionForm == '') {
        //Если формы для выбора не задана: вызываем форму подбора по умолчанию
        form.selectFromArray(widget.label, '', (items) {
          widget.dataItem.setFieldValue(widget.fieldName, items);
          if (widget.onChanged != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) => widget.onChanged!(widget.dataItem));
          }
          if (widget.onEditingComplete != null) {
            widget.onEditingComplete!(widget.dataItem, widget.fieldName);
          }
          _notifierAll.value++;
        }, filter: filter);
      } else {
        NsgNavigator.instance.toPage(widget.selectionForm);
      }
    } else if (inputType == NsgInputType.dateValue) {
      final currentDateValue = widget.dataItem[widget.fieldName];
      final hasDateValue = currentDateValue is DateTime && !NsgDateHelper.isEmptyDate(currentDateValue);
      final resolvedDateValue = hasDateValue ? currentDateValue : NsgDateHelper.minDate;
      final fallbackDateValue = widget.initialDateTime ?? NsgPeriod.beginOfDay(DateTime.now());
      widget.formatDateTime == 'HH:mm'
          ? NsgTimePicker(
              dateForTime: hasDateValue ? resolvedDateValue : DateTime.now(),
              initialTime: Duration(
                hours: (hasDateValue ? resolvedDateValue : DateTime.now()).hour,
                minutes: (hasDateValue ? resolvedDateValue : DateTime.now()).minute,
              ),
              onClose: (Duration endDate) {},
            ).showPopup(context, (hasDateValue ? resolvedDateValue : DateTime.now()).hour, (hasDateValue ? resolvedDateValue : DateTime.now()).minute, (value) {
              widget.dataItem[widget.fieldName] = value;
              if (widget.onChanged != null) {
                widget.onChanged!(widget.dataItem);
              }
              if (widget.onEditingComplete != null) {
                widget.onEditingComplete!(widget.dataItem, widget.fieldName);
              }
              _notifierAll.value++;
            })
          : NsgDatePicker(
              firstDateTime: widget.firstDateTime,
              lastDateTime: widget.lastDateTime,
              // initialTime: DateTime(01, 01, 01).isAtSameMomentAs(widget.dataItem[widget.fieldName]) ||
              //         DateTime(1754, 01, 01).isAtSameMomentAs(widget.dataItem[widget.fieldName])
              initialTime: !hasDateValue || resolvedDateValue.year < 1900 ? fallbackDateValue : resolvedDateValue,
              onClose: (value) {},
            ).showPopup(context, hasDateValue ? resolvedDateValue : fallbackDateValue, (value) {
              widget.dataItem[widget.fieldName] = value;
              if (widget.onChanged != null) {
                widget.onChanged!(widget.dataItem);
              }
              if (widget.onEditingComplete != null) {
                widget.onEditingComplete!(widget.dataItem, widget.fieldName);
              }
              // widget.dataItem[widget.fieldName] = value;
              _notifierAll.value++;
            });
    }
  }

  Widget _buildBoolWidget(bool fieldValue) {
    var animKey = ValueKey(widget.fieldName);
    Widget boolBox =
        widget.boolWidget ??
        StatefulBuilder(
          key: animKey,
          builder:
              ((context, update) => NsgSwitchHorizontal(
                style: widget.nsgSwitchHorizontalStyle,
                text: widget.label,
                isOn: fieldValue,
                onTap: () {
                  fieldValue = !fieldValue;
                  widget.dataItem.setFieldValue(widget.fieldName, fieldValue);
                  if (widget.onEditingComplete != null) {
                    widget.onEditingComplete!(widget.dataItem, widget.fieldName);
                  }
                  if (widget.updateController != null) {
                    widget.updateController!.update();
                  } else {
                    update(() {});
                  }
                },
                child: widget.child,
              )
              //  CupertinoSwitch(
              //     trackColor: widget.trackColor ?? ControlOptions.instance.colorMainDarker,
              //     activeColor: widget.activeColor ?? ControlOptions.instance.colorMain,
              //     thumbColor: widget.thumbColor ?? ControlOptions.instance.colorGrey,
              //     value: fieldValue,
              //     onChanged: (value) {
              //       fieldValue = !fieldValue;
              //       widget.dataItem.setFieldValue(widget.fieldName, fieldValue);
              //       if (widget.updateController != null) {
              //         widget.updateController!.update();
              //       } else {
              //         setState(() {});
              //       }
              //     })
              ),
        );

    return Container(
      //key: widget.key ?? GlobalKey(),
      margin: widget.margin ?? nsgtheme.nsgInputMargin,
      //padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
      decoration: BoxDecoration(
        color: widget.filledColor ?? ControlOptions.instance.colorMainBack,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        //border: Border(bottom: BorderSide(width: 1, color: widget.borderColor ?? nsgtheme.nsgInputBorderColor))
      ),
      child: boolBox,
      //  Row(
      //   children: widget.boolBoxPosition == BoolBoxPosition.end ? [label, boolBox] : [boolBox, label],
      // )
    );
  }
}

// Определяем параметры границ текстового поля
OutlineInputBorder defaultOutlineBorder({Color? color, double? borderRadius}) {
  return OutlineInputBorder(
    borderSide: BorderSide(color: color ?? ControlOptions.instance.colorGreyLighter),
    borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? ControlOptions.instance.borderRadius)),
  );
}

OutlineInputBorder errorOutlineBorder({double? borderRadius}) {
  return OutlineInputBorder(
    borderSide: BorderSide(color: ControlOptions.instance.colorError),
    borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? ControlOptions.instance.borderRadius)),
  );
}

OutlineInputBorder focusedOutlineBorder({double? borderRadius, Color? color}) {
  return OutlineInputBorder(
    borderSide: BorderSide(color: color ?? ControlOptions.instance.colorMain),
    borderRadius: BorderRadius.all(Radius.circular(borderRadius ?? ControlOptions.instance.borderRadius)),
  );
}

UnderlineInputBorder defaultUnderlineBorder({Color? color}) {
  return UnderlineInputBorder(
    borderSide: BorderSide(color: color ?? ControlOptions.instance.colorMain),
    borderRadius: BorderRadius.zero,
  );
}
