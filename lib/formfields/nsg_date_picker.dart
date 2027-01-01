// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nsg_controls/dialog/show_nsg_dialog.dart';
import 'package:nsg_controls/nsg_controls.dart';
import 'package:flutter/services.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../helpers.dart';

class NsgDatePicker extends StatefulWidget {
  final String? label;
  final TextAlign textAlign;
  final EdgeInsets margin;
  final DateTime initialTime;
  final bool? disabled;
  final DateTime? firstDateTime;
  final DateTime? lastDateTime;
  final Widget? labelWidget;

  // final Color? outlineBorderColor;

  // final TextFormFieldType textFormFieldType;

  // final BorderRadiusGeometry? borderRadius;

  // final Color? fieldColor;

  // final Widget? lableWidget;

  // final TextStyle? textStyle;

  /// Убирает отступы сверху и снизу, убирает текст валидации
  final bool simple;
  final Function(DateTime endDate) onClose;

  const NsgDatePicker({
    super.key,
    required this.initialTime,
    // this.textFormFieldType = TextFormFieldType.underlineInputBorder,
    required this.onClose,
    this.firstDateTime,
    this.lastDateTime,
    this.label = '',
    this.labelWidget,
    this.textAlign = TextAlign.center,
    this.disabled = false,
    this.margin = const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
    this.simple = false,
    // this.outlineBorderColor,
    // this.borderRadius,
    // this.fieldColor,
    // this.lableWidget,
    // this.textStyle,
  });

  void showPopup(BuildContext context, DateTime date, Function(DateTime endDate) onClose) {
    DateTime selectedDate = date;
    //Если не задана дата (<1755) устанавливаем initialTime как начальную
    //Иначе, при нажатии на галку не происходит выбор даты
    if (selectedDate.year < 1800) {
      selectedDate = initialTime;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) => NsgPopUp(
        title: label ?? tranControls.select_date,
        //height: 410,
        onConfirm: () {
          onClose(selectedDate);
        },
        onCancel: () {
          Navigator.of(context).pop();
          //Get.back();
        },
        getContent: () => [
          DatePickerContent(
            textAlign: textAlign,
            firstDateTime: firstDateTime,
            lastDateTime: lastDateTime,
            initialTime: initialTime,
            onChange: (endDate) {
              selectedDate = endDate;
            },
          ),
        ],
      ),
    );
  }

  @override
  State<NsgDatePicker> createState() => _NsgDatePickerState();
}

class _NsgDatePickerState extends State<NsgDatePicker> {
  DateTime _initTime = DateTime.now();
  late double textScaleFactor;

  @override
  void initState() {
    super.initState();
    _initTime = widget.initialTime;
  }

  @override
  Widget build(BuildContext context) {
    textScaleFactor = MediaQuery.of(context).textScaleFactor;
    inkWellWrapper({required Widget child}) {
      if (widget.disabled == true) {
        return child;
      } else {
        return InkWell(
          onTap: widget.disabled != true
              ? () {
                  NsgDatePicker(initialTime: _initTime, onClose: (value) {}).showPopup(context, _initTime, (value) {
                    if (!mounted) return;
                    widget.onClose(value);
                    if (mounted) {
                      setState(() => _initTime = value);
                    }
                  });
                }
              : null,
          child: child,
        );
      }
    }

    return inkWellWrapper(
      child: Padding(
        padding: widget.margin,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.simple != true)
              SizedBox(
                //  height: 12 * textScaleFactor,
                child: Text(
                  widget.label!,
                  textAlign: widget.textAlign,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: nsgtheme.sizeS, color: nsgtheme.colorPrimary),
                ),
              ),
            Container(
              padding: const EdgeInsets.fromLTRB(0, 4, 0, 2),
              //  height: 24 * textScaleFactor - 1,
              decoration: BoxDecoration(
                // color: widget.fieldColor ?? Colors.transparent,
                // borderRadius: widget.borderRadius,
                border:
                    // widget.textFormFieldType == TextFormFieldType.outlineInputBorder
                    //     ? Border.fromBorderSide(
                    //         BorderSide(color: widget.outlineBorderColor ?? nsgtheme.colorGreyLighter),
                    //       )
                    Border(bottom: BorderSide(width: 1, color: nsgtheme.colorMain)),
              ),
              child: Row(
                children: [
                  if (widget.disabled == true)
                    Padding(
                      padding: const EdgeInsets.only(right: 3.0),
                      child: Icon(Icons.lock, size: 12, color: nsgtheme.colorMain),
                    ),
                  Expanded(
                    child:
                        widget.labelWidget ??
                        Text(
                          NsgUserDate.instance.formatShortDate(_initTime),
                          textAlign: widget.textAlign,
                          style:
                              // widget.textStyle ??
                              TextStyle(fontSize: nsgtheme.sizeM),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DatePickerContent extends StatefulWidget {
  final DateTime initialTime;
  final Function(DateTime endDate) onChange;
  final TextAlign textAlign;
  final DateTime? firstDateTime;
  final DateTime? lastDateTime;
  const DatePickerContent({super.key, this.firstDateTime, this.lastDateTime, required this.initialTime, required this.textAlign, required this.onChange});

  @override
  State<DatePickerContent> createState() => _DatePickerContentState();
}

class _DatePickerContentState extends State<DatePickerContent> {
  String _initialTime = '';
  DateTime _initialTime2 = DateTime.now();
  final textController = TextEditingController();
  final _legacyMask = MaskTextInputFormatter(mask: '##.##.####');
  var firstDate = DateTime.now().subtract(const Duration(days: 200));
  var lastDate = DateTime.now().add(const Duration(days: 200));
  @override
  void initState() {
    //textController.text = _initialTime;
    //var loc = Localizations.localeOf(context).languageCode;

    textController.text = NsgUserDate.instance.formatDate(widget.initialTime);
    _syncLegacyMask();
    _initialTime = textController.text;
    _initialTime2 = widget.initialTime;
    textController.addListener(textChanged);
    super.initState();
  }

  bool _ignoreChange = false;

  // Программная запись в controller обходит inputFormatters. Маска должна
  // знать весь текущий текст до первой замены выделенного сегмента (#4602).
  void _syncLegacyMask() {
    if (!NsgUserDate.instance.legacy) return;
    _legacyMask.updateMask(
      mask: '##.##.####',
      newValue: TextEditingValue(text: textController.text),
    );
  }

  bool get _onPhone => NsgUserDate.instance.phonePicker(!kIsWeb && (Platform.isAndroid || Platform.isIOS));

  void textChanged() {
    if (_ignoreChange) return;
    if (NsgUserDate.instance.legacy) {
      final parsed = NsgUserDate.instance.tryParseDate(textController.text);
      if (parsed == null) return;
      _initialTime = textController.text;
      _initialTime2 = parsed;
      if (_onPhone) {
        datepicker?.setState(_initialTime2);
      } else {
        calendarpicker?.setState(_initialTime2);
      }
      widget.onChange(_initialTime2);
      return;
    }
    final parsed = NsgUserDate.instance.tryParseDate(textController.text);
    if (parsed == null) {
      _publish(false);
      return;
    }
    _initialTime = textController.text;
    _initialTime2 = parsed;
    if (_onPhone) {
      datepicker?.setState(_initialTime2);
    } else {
      calendarpicker?.setState(_initialTime2);
    }
    widget.onChange(_initialTime2);
    _publish(true);
  }

  void _publish(bool valid) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      NsgPopUp.setConfirmEnabled(context, valid);
      setState(() {});
    });
  }

  String? _dateError() {
    final text = textController.text.trim();
    if (text.isEmpty) return null;
    if (NsgUserDate.instance.tryParseDate(text) == null) return nsgControlsText(context, (labels) => labels.invalid_date);
    return null;
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_initialTime.isEmpty) {
      _initialTime = NsgUserDate.instance.formatDate(widget.initialTime);
      _initialTime2 = widget.initialTime;
    }
    final legacy = NsgUserDate.instance.legacy;
    final hint = NsgUserDate.instance.dateHint;
    final separators = hint.replaceAll(RegExp(r'\d'), '');
    final allowed = RegExp('[0-9${RegExp.escape(separators)}]');
    final onPhone = _onPhone;
    final fieldWidth = (hint.length * 14.0 + 32).clamp(150.0, 240.0);
    final inputCursorColor = nsgtheme.nsgDatePickerInputCursorColor ?? nsgtheme.colorBase.b100;
    final inputBorderColor = nsgtheme.nsgDatePickerInputBorderColor ?? nsgtheme.colorMainDark;
    final inputFocusedBorderColor = nsgtheme.nsgDatePickerInputFocusedBorderColor ?? nsgtheme.colorMainText;
    final inputTextColor = nsgtheme.nsgDatePickerTextColor ?? nsgtheme.colorText;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        SizedBox(
          height: legacy ? 40 : null,
          width: legacy ? 150 : fieldWidth,
          child: TextFormField(
            readOnly: onPhone && !legacy,
            inputFormatters: legacy ? [_legacyMask] : [FilteringTextInputFormatter.allow(allowed)],
            keyboardType: TextInputType.number,
            cursorColor: inputCursorColor,
            textAlign: widget.textAlign,
            controller: textController,
            decoration: InputDecoration(
              hintText: legacy ? null : hint,
              errorText: legacy ? null : _dateError(),
              hintStyle: TextStyle(color: inputTextColor),
              errorStyle: TextStyle(color: inputTextColor),
              labelText: '',
              contentPadding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
              isDense: true,
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: inputBorderColor)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: inputFocusedBorderColor)),
              labelStyle: TextStyle(color: nsgtheme.colorMainDark, backgroundColor: Colors.transparent),
            ),
            // key: GlobalKey(),
            onEditingComplete: () {
              FocusScope.of(context).unfocus();
            },
            onChanged: (String value) {
              //
            },

            style: TextStyle(color: inputTextColor, fontSize: 24),
          ),
        ),
        onPhone ? SizedBox(width: 300, height: 280, child: getCupertinoPicker()) : SizedBox(height: 250, width: 300, child: getCalendarPicker()),
      ],
    );
  }

  NsgCalendarDatePicker? calendarpicker;
  Widget getCalendarPicker() {
    calendarpicker = NsgCalendarDatePicker(
      lastDateTime: widget.lastDateTime,
      firstDateTime: widget.firstDateTime,
      initialDateTime: _initialTime2,
      onDateTimeChanged: (DateTime value) {
        // Раньше onChange и _publish: их setState пересоздаёт сетку
        // с initialDateTime. Без этой записи подсветка возвращалась
        // на день открытия, а в поле уже стояла выбранная дата.
        _initialTime2 = value;
        widget.onChange(value);
        _initialTime = NsgUserDate.instance.formatDate(value);
        _ignoreChange = true;
        textController.text = _initialTime;
        _syncLegacyMask();
        textController.selection = TextSelection.fromPosition(const TextPosition(offset: 0));
        _ignoreChange = false;
        _publish(true);
      },
    );
    return calendarpicker!;
  }

  NsgCupertinoDatePicker? datepicker;
  Widget getCupertinoPicker() {
    datepicker = NsgCupertinoDatePicker(
      lastDateTime: widget.lastDateTime,
      firstDateTime: widget.firstDateTime,
      initialDateTime: _initialTime2,
      onDateTimeChanged: (DateTime value) {
        _initialTime2 = value;
        widget.onChange(value);
        _initialTime = NsgUserDate.instance.formatDate(value);
        _ignoreChange = true;
        textController.text = _initialTime;
        _syncLegacyMask();
        textController.selection = TextSelection.fromPosition(const TextPosition(offset: 0));
        _ignoreChange = false;
        _publish(true);
      },
    );
    return datepicker!;
  }
}

// ignore: must_be_immutable
class NsgCupertinoDatePicker extends StatefulWidget {
  DateTime initialDateTime;
  final DateTime? lastDateTime;
  final DateTime? firstDateTime;
  final ValueChanged<DateTime> onDateTimeChanged;

  NsgCupertinoDatePicker({super.key, this.firstDateTime, this.lastDateTime, required this.initialDateTime, required this.onDateTimeChanged});

  @override
  State<NsgCupertinoDatePicker> createState() => NsgCupertinoDateState();

  NsgCupertinoDateState? currentState;

  void setState(DateTime date) {
    if (currentState != null) {
      initialDateTime = date;
      currentState!.externalSetState();
    }
  }
}

class NsgCupertinoDateState extends State<NsgCupertinoDatePicker> {
  /// Дата, на которой барабан стоит сейчас.
  late DateTime _wheelDate;

  /// Меняется, только когда дату сменили снаружи: новый барабан встаёт на неё.
  ///
  /// Пересоздавать барабан в ответ на его же выбор нельзя: он ещё крутится.
  /// Прокрутка обрывалась на соседнем дне, а `CupertinoPicker` читал
  /// контроллер снятого списка и падал с `No element` (futbolista-tasks#4455).
  int _wheel = 0;

  @override
  void initState() {
    widget.currentState = this;
    _wheelDate = widget.initialDateTime;
    super.initState();
  }

  @override
  void didUpdateWidget(NsgCupertinoDatePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.currentState = this;
    _followExternalDate();
  }

  void externalSetState() {
    setState(_followExternalDate);
  }

  void _followExternalDate() {
    if (DateUtils.isSameDay(_wheelDate, widget.initialDateTime)) return;
    _wheelDate = widget.initialDateTime;
    _wheel++;
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoTheme(
      data: CupertinoThemeData(
        textTheme: CupertinoTextThemeData(dateTimePickerTextStyle: TextStyle(fontSize: 16, color: nsgtheme.colorText)),
      ),
      child: CupertinoDatePicker(
        maximumDate: widget.lastDateTime ?? DateTime.now().add(const Duration(days: 365 * 2)),
        minimumDate: widget.firstDateTime ?? DateTime(0),
        key: ValueKey(_wheel),
        mode: CupertinoDatePickerMode.date,
        initialDateTime: widget.initialDateTime,
        onDateTimeChanged: (d) {
          _wheelDate = d;
          widget.onDateTimeChanged(d);
        },
        use24hFormat: true,
        minuteInterval: 1,
      ),
    );
  }
}

// ignore: must_be_immutable
class NsgCalendarDatePicker extends StatefulWidget {
  DateTime initialDateTime;
  final DateTime? lastDateTime;
  final DateTime? firstDateTime;
  final ValueChanged<DateTime> onDateTimeChanged;

  NsgCalendarDatePicker({super.key, this.lastDateTime, this.firstDateTime, required this.initialDateTime, required this.onDateTimeChanged});

  @override
  State<NsgCalendarDatePicker> createState() => NsgCalendarDatePickerState();

  NsgCalendarDatePickerState? currentState;

  void setState(DateTime date) {
    if (currentState != null) {
      initialDateTime = date;
      currentState!.externalSetState();
    }
  }
}

class NsgCalendarDatePickerState extends State<NsgCalendarDatePicker> {
  @override
  void initState() {
    widget.currentState = this;
    super.initState();
  }

  void externalSetState() {
    setState(() {});
  }

  bool get _hasCustomCalendarColors =>
      nsgtheme.nsgDatePickerBackgroundColor != null ||
      nsgtheme.nsgDatePickerTextColor != null ||
      nsgtheme.nsgDatePickerSelectedDayBackgroundColor != null ||
      nsgtheme.nsgDatePickerSelectedDayTextColor != null ||
      nsgtheme.nsgDatePickerTodayTextColor != null ||
      nsgtheme.nsgDatePickerDayOverlayColor != null;

  @override
  Widget build(BuildContext context) {
    var lastDate = widget.initialDateTime.isBefore(DateTime.now().add(const Duration(days: 365 * 2)))
        ? DateTime.now().add(const Duration(days: 365 * 2))
        : widget.initialDateTime;

    final calendarPicker = CalendarDatePicker(
      // Новый GlobalKey на каждом build сбрасывал выбор на initialDate.
      // Ключ меняется только вместе с начальным днём: так ввод в поле
      // по-прежнему переносит сетку, а чужой setState выбор не трогает.
      key: ValueKey<DateTime>(DateTime(widget.initialDateTime.year, widget.initialDateTime.month, widget.initialDateTime.day)),
      firstDate: widget.firstDateTime ?? DateTime(0),
      lastDate: widget.lastDateTime ?? lastDate,
      initialDate: widget.initialDateTime,
      onDateChanged: (d) {
        widget.onDateTimeChanged(d);
      },
    );

    if (!_hasCustomCalendarColors) {
      return Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 15),
        child: Theme(
          data: Theme.of(context).copyWith(
            inputDecorationTheme: InputDecorationTheme(fillColor: nsgtheme.colorPrimary),
            colorScheme: ColorScheme.light(
              primary: nsgtheme.colorTertiary,
              onPrimary: nsgtheme.colorText,
              onSurface: nsgtheme.colorText.withAlpha(80),
              secondary: nsgtheme.colorText,
              tertiary: nsgtheme.colorText,
            ),
          ),
          child: calendarPicker,
        ),
      );
    }

    final backgroundColor = nsgtheme.nsgDatePickerBackgroundColor ?? nsgtheme.colorMainBack;
    final textColor = nsgtheme.nsgDatePickerTextColor ?? nsgtheme.colorText;
    final selectedDayBackgroundColor = nsgtheme.nsgDatePickerSelectedDayBackgroundColor ?? nsgtheme.colorMain;
    final selectedDayTextColor = nsgtheme.nsgDatePickerSelectedDayTextColor ?? nsgtheme.colorPrimaryText;
    final todayTextColor = nsgtheme.nsgDatePickerTodayTextColor ?? nsgtheme.colorMainDark;
    final dayOverlayColor = nsgtheme.nsgDatePickerDayOverlayColor ?? nsgtheme.colorMain.withAlpha(35);
    final datePickerTheme = DatePickerThemeData(
      backgroundColor: backgroundColor,
      surfaceTintColor: Colors.transparent,
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return selectedDayTextColor;
        }
        return textColor;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return selectedDayBackgroundColor;
        }
        return Colors.transparent;
      }),
      dayOverlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed) || states.contains(WidgetState.hovered) || states.contains(WidgetState.focused)) {
          return dayOverlayColor;
        }
        return null;
      }),
      todayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return selectedDayTextColor;
        }
        return todayTextColor;
      }),
      todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return selectedDayBackgroundColor;
        }
        return Colors.transparent;
      }),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 15),
      child: DatePickerTheme(
        data: datePickerTheme,
        child: Theme(
          data: Theme.of(context).copyWith(
            textTheme: Theme.of(context).textTheme.apply(bodyColor: textColor, displayColor: textColor),
            inputDecorationTheme: InputDecorationTheme(fillColor: backgroundColor),
            colorScheme: ColorScheme.light(
              primary: selectedDayBackgroundColor,
              onPrimary: selectedDayTextColor,
              secondary: todayTextColor,
              onSecondary: selectedDayTextColor,
              surface: backgroundColor,
              onSurface: textColor,
              tertiary: todayTextColor,
            ),
          ),
          child: calendarPicker,
        ),
      ),
    );
  }
}

/// Компактные поля диапазона после [NsgUserDate.install].
///
/// Пока экземпляр в legacy, формат, разбор и подсказка остаются у Material,
/// как у [GregorianCalendarDelegate]. После install компактный ввод читает
/// [NsgUserDate]. Страну в локаль диалога не подставляем.
class NsgUserDateCalendarDelegate extends GregorianCalendarDelegate {
  const NsgUserDateCalendarDelegate();

  @override
  String formatCompactDate(DateTime date, MaterialLocalizations localizations) {
    if (NsgUserDate.instance.legacy) return super.formatCompactDate(date, localizations);
    return NsgUserDate.instance.formatDate(date);
  }

  @override
  DateTime? parseCompactDate(String? inputString, MaterialLocalizations localizations) {
    if (NsgUserDate.instance.legacy) return super.parseCompactDate(inputString, localizations);
    if (inputString == null) return null;
    return NsgUserDate.instance.tryParseDate(inputString);
  }

  @override
  String dateHelpText(MaterialLocalizations localizations) {
    if (NsgUserDate.instance.legacy) return super.dateHelpText(localizations);
    return NsgUserDate.instance.dateHint;
  }
}

/// Тема диапазонного календаря. Светлая схема Material оставляла
/// `onSurfaceVariant` и `titleMedium` чёрными на тёмном `colorMainBack`.
ThemeData nsgDateRangePickerTheme(ThemeData parent) {
  final background = nsgtheme.colorMainBack;
  final text = nsgtheme.colorText;
  final selectedText = nsgtheme.colorPrimaryText;
  final accent = nsgtheme.colorMain;
  final accentDark = nsgtheme.colorMainDark;
  final darkSurface = background.computeLuminance() < 0.4;
  final scheme = (darkSurface ? const ColorScheme.dark() : const ColorScheme.light()).copyWith(
    primary: accent,
    onPrimary: selectedText,
    secondary: accentDark,
    onSecondary: selectedText,
    surface: background,
    onSurface: text,
    onSurfaceVariant: text,
    outline: accent.withAlpha(150),
  );
  TextStyle paint(TextStyle? style) => (style ?? const TextStyle()).copyWith(color: text);
  final textTheme = parent.textTheme.apply(bodyColor: text, displayColor: text).copyWith(
    titleMedium: paint(parent.textTheme.titleMedium),
    bodyLarge: paint(parent.textTheme.bodyLarge),
    bodyMedium: paint(parent.textTheme.bodyMedium),
    labelLarge: paint(parent.textTheme.labelLarge),
  );
  return parent.copyWith(
    brightness: scheme.brightness,
    textTheme: textTheme,
    colorScheme: scheme,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: accentDark,
      selectionColor: accent.withAlpha(80),
      selectionHandleColor: accentDark,
    ),
    inputDecorationTheme: InputDecorationTheme(
      floatingLabelStyle: TextStyle(color: text),
      labelStyle: TextStyle(color: text.withAlpha(170)),
      hintStyle: TextStyle(color: text.withAlpha(140)),
      fillColor: background,
      enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: accent.withAlpha(150))),
      focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: accentDark, width: 2)),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: accentDark,
        textStyle: TextStyle(fontSize: nsgtheme.sizeM, fontWeight: FontWeight.w600),
      ),
    ),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: background,
      rangePickerBackgroundColor: background,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: accent,
      headerForegroundColor: selectedText,
      rangePickerHeaderBackgroundColor: accent,
      rangePickerHeaderForegroundColor: selectedText,
      weekdayStyle: TextStyle(color: text),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: TextStyle(color: text),
        hintStyle: TextStyle(color: text),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: accent.withAlpha(150))),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: accentDark, width: 2)),
      ),
      rangeSelectionBackgroundColor: accent.withAlpha(70),
      rangeSelectionOverlayColor: WidgetStatePropertyAll(accent.withAlpha(35)),
      todayForegroundColor: WidgetStatePropertyAll(accentDark),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return selectedText;
        return text;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return accent;
        return Colors.transparent;
      }),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

Future<DateTimeRange?> showNsgDateRangePicker({
  required BuildContext context,
  required DateTimeRange initialDateRange,
  required DateTime firstDate,
  required DateTime lastDate,
  bool barrierDismissible = true,
}) async {
  final selectedRange = await showNsgDialog(
    context: context,
    showTitle: false,
    showCancelButton: false,
    buttons: const [],
    barrierDismissible: barrierDismissible,
    padding: EdgeInsets.zero,
    contentPadding: EdgeInsets.zero,
    child: Theme(
      data: nsgDateRangePickerTheme(Theme.of(context)),
      child: DateRangePickerDialog(
        initialDateRange: initialDateRange,
        firstDate: firstDate,
        lastDate: lastDate,
        calendarDelegate: NsgUserDate.instance.legacy ? const GregorianCalendarDelegate() : const NsgUserDateCalendarDelegate(),
      ),
    ),
  );

  if (selectedRange is DateTimeRange) {
    return selectedRange;
  }
  return null;
}
