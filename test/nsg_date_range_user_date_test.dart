import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:nsg_controls/formfields/nsg_date_picker.dart';
import 'package:nsg_controls/formfields/nsg_user_date.dart';
import 'package:nsg_controls/localization/nsg_controls_localizations.dart';
import 'package:nsg_controls/nsg_control_options.dart';

/// Клавиатура диапазона: язык Material остаётся `en` без страны.
/// Регион приходит только через [NsgUserDate.install].
void main() {
  setUpAll(() => ControlOptions.instance = ControlOptions());

  tearDown(() {
    NsgUserDate.install(NsgUserDate.legacy());
    Get.reset();
  });

  final dec1 = DateTime(2026, 12, 1);
  final dec2 = DateTime(2026, 12, 2);
  final dec31 = DateTime(2026, 12, 31);
  final feb12 = DateTime(2026, 2, 12);
  final initial = DateTimeRange(start: dec1, end: dec31);

  NsgUserDate resolve(String language, String? country) {
    return NsgUserDate.resolve(
      appLanguage: Locale(language),
      deviceLocales: [Locale(language, country)],
      mobile: false,
      alwaysUse24Hour: true,
    );
  }

  Future<({String opened, DateTimeRange? saved, String? hint})> keyboard({
    required WidgetTester tester,
    required DateTimeRange range,
    String? typed,
    bool confirm = true,
  }) async {
    DateTimeRange? saved;
    tester.view.physicalSize = const Size(640, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Get.reset();
    await tester.pumpWidget(const SizedBox());

    await tester.pumpWidget(
      GetMaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: NsgControlsLocalizations.localizationsDelegates,
        supportedLocales: NsgControlsLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              return TextButton(
                onPressed: () async {
                  saved = await showNsgDateRangePicker(
                    context: context,
                    initialDateRange: range,
                    firstDate: DateTime(2020, 1, 1),
                    lastDate: DateTime(2030, 12, 31),
                  );
                },
                child: const Text('open'),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(DateRangePickerDialog), findsOneWidget);
    final dialog = tester.widget<DateRangePickerDialog>(find.byType(DateRangePickerDialog));
    expect(dialog.initialDateRange!.start, range.start);
    expect(dialog.initialDateRange!.end, range.end);
    final dialogContext = tester.element(find.byType(DateRangePickerDialog));
    final locale = Localizations.localeOf(dialogContext);
    expect(locale.languageCode, 'en');
    expect(locale.countryCode, isNull);
    if (NsgUserDate.instance.legacy) {
      expect(dialog.calendarDelegate, isA<GregorianCalendarDelegate>());
      expect(dialog.calendarDelegate, isNot(isA<NsgUserDateCalendarDelegate>()));
    } else {
      expect(dialog.calendarDelegate, isA<NsgUserDateCalendarDelegate>());
    }

    await tester.tap(find.byTooltip('Switch to input'));
    await tester.pumpAndSettle();

    final start = find.byType(TextField).first;
    final field = tester.widget<TextField>(start);
    final opened = field.controller!.text;
    final hint = field.decoration?.hintText;
    if (typed != null) {
      await tester.enterText(start, typed);
      await tester.pump();
    }
    if (confirm) {
      await tester.tap(find.widgetWithText(TextButton, 'OK'));
      await tester.pumpAndSettle();
    }
    return (opened: opened, saved: saved, hint: hint);
  }

  test('en_GB 2/12/2026 — 2 декабря, ru не читает косую черту, en_US остаётся февралём', () {
    final enGb = resolve('en', 'GB');
    expect(enGb.formatDate(dec1), '01/12/2026');
    expect(enGb.formatDate(dec2), '02/12/2026');
    expect(enGb.tryParseDate('02/12/2026'), dec2);
    expect(enGb.tryParseDate('2/12/2026'), dec2);
    expect(resolve('th', 'TH').tryParseDate('2/12/2026'), dec2);
    expect(resolve('ru', 'RU').tryParseDate('02.12.2026'), dec2);
    expect(resolve('ru', 'RU').tryParseDate('2/12/2026'), isNull);
    expect(resolve('en', 'US').tryParseDate('2/12/2026'), feb12);
    expect(resolve('en', null).formatDate(dec1), '01.12.2026');
    expect(resolve('en', null).tryParseDate('2/12/2026'), isNull);
  });

  testWidgets('без install en остаётся на Material: 12/1/2026 и 2/12/2026 — 12 февраля', (tester) async {
    NsgUserDate.install(NsgUserDate.legacy());
    expect(NsgUserDate.instance.legacy, isTrue);

    final first = await keyboard(tester: tester, range: initial, typed: '2/12/2026');
    expect(first.opened, '12/1/2026');
    expect(first.opened, isNot('01.12.2026'));
    expect(first.hint, 'mm/dd/yyyy');
    expect(first.saved!.start, feb12);

    final again = await keyboard(tester: tester, range: first.saved!, confirm: false);
    expect(again.opened, '2/12/2026');
    expect(again.hint, 'mm/dd/yyyy');
  });

  testWidgets('en-GB: ввод 2/12/2026 сохраняет 2 декабря и снова открывается как 02/12/2026', (tester) async {
    NsgUserDate.install(resolve('en', 'GB'));

    final first = await keyboard(tester: tester, range: initial, typed: '2/12/2026');
    expect(first.opened, '01/12/2026');
    expect(first.opened, isNot('12/1/2026'));
    expect(first.hint, '03/11/2026');
    expect(first.saved!.start, dec2);
    expect(first.saved!.start, isNot(feb12));

    final again = await keyboard(tester: tester, range: first.saved!, confirm: false);
    expect(again.opened, '02/12/2026');
  });

  testWidgets('th: 2/12/2026 это 2 декабря и так же читается при повторном открытии', (tester) async {
    NsgUserDate.install(resolve('th', 'TH'));
    final first = await keyboard(tester: tester, range: initial, typed: '2/12/2026');
    expect(first.opened, '1/12/2026');
    expect(first.saved!.start, dec2);
    expect(first.saved!.start.year, 2026);

    final again = await keyboard(
      tester: tester,
      range: first.saved!,
      confirm: false,
    );
    expect(again.opened, '2/12/2026');
  });

  testWidgets('ru: 02.12.2026 это 2 декабря, косая черта не становится февралём', (tester) async {
    NsgUserDate.install(resolve('ru', 'RU'));
    final slash = await keyboard(tester: tester, range: initial, typed: '2/12/2026');
    expect(slash.opened, '01.12.2026');
    expect(slash.saved, isNull);

    final first = await keyboard(tester: tester, range: initial, typed: '02.12.2026');
    expect(first.saved!.start, dec2);

    final again = await keyboard(tester: tester, range: first.saved!, confirm: false);
    expect(again.opened, '02.12.2026');
  });

  testWidgets('en без страны остаётся dd.MM.yyyy, en-US по-прежнему месяц первым', (tester) async {
    NsgUserDate.install(resolve('en', null));
    final bare = await keyboard(tester: tester, range: initial, typed: '02.12.2026');
    expect(bare.opened, '01.12.2026');
    expect(bare.saved!.start, dec2);
    final bareAgain = await keyboard(tester: tester, range: bare.saved!, confirm: false);
    expect(bareAgain.opened, '02.12.2026');

    NsgUserDate.install(resolve('en', 'US'));
    final us = await keyboard(tester: tester, range: initial, typed: '2/12/2026');
    expect(us.opened, '12/1/2026');
    expect(us.saved!.start, feb12);
    final usAgain = await keyboard(tester: tester, range: us.saved!, confirm: false);
    expect(usAgain.opened, '2/12/2026');
  });
}
