// NSG-SOFT/futbolista-tasks#4455.
//
// На телефоне барабан даты пересоздавался после каждого своего выбора. Тап
// по дню через один выбирал соседний день, а снятый барабан бросал
// «Bad state: No element».
import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nsg_controls/formfields/nsg_date_picker.dart';
import 'package:nsg_controls/formfields/nsg_user_date.dart';
import 'package:nsg_controls/nsg_control_options.dart';
import 'package:nsg_controls/nsg_popup.dart';

void main() {
  setUpAll(() {
    ControlOptions.instance = ControlOptions(colorMainBack: Colors.white, colorText: Colors.black, colorTertiary: Colors.blue);
  });
  tearDown(() => NsgUserDate.install(NsgUserDate.legacy()));

  Future<List<DateTime>> open(WidgetTester tester) async {
    NsgUserDate.install(
      NsgUserDate.resolve(appLanguage: const Locale('ru'), deviceLocales: const [Locale('ru', 'RU')], mobile: true, alwaysUse24Hour: true),
    );
    final changes = <DateTime>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NsgPopUp(
            title: 'Дата',
            height: 520,
            getContent: () => [
              DatePickerContent(
                initialTime: DateTime(2026, 11, 15),
                firstDateTime: DateTime(2020),
                lastDateTime: DateTime(2030),
                textAlign: TextAlign.center,
                onChange: changes.add,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return changes;
  }

  TextEditingController field(WidgetTester tester) => tester.widget<TextFormField>(find.byType(TextFormField)).controller!;
  Finder day(int value) => find.descendant(of: find.byType(CupertinoDatePicker), matching: find.text('$value'));

  /// День, на котором барабан стоит на самом деле: строка в его середине.
  void expectWheelAt(WidgetTester tester, int value) {
    final middle = tester.getCenter(find.byType(CupertinoDatePicker)).dy;
    expect(tester.getCenter(day(value)).dy, moreOrLessEquals(middle, epsilon: 2));
  }

  for (final target in [17, 13]) {
    testWidgets('тап по $target выбирает $target, а не соседний день', (tester) async {
      final changes = await open(tester);
      expectWheelAt(tester, 15);
      // Ошибку тапа ловим отдельно: иначе она обрывает тест раньше, чем видно,
      // какой день выбрался, а неверный день хуже самой ошибки.
      final errors = <Object>[];
      final finger = TestPointer();
      final down = finger.down(tester.getCenter(day(target)));
      runZonedGuarded(() {
        tester.binding.handlePointerEvent(down);
        tester.binding.handlePointerEvent(finger.up());
      }, (error, _) => errors.add(error));
      // Кадры как на телефоне: шагом 100 мс барабан проскакивает соседний день.
      await tester.pumpAndSettle(const Duration(milliseconds: 16));
      expect(changes.last, DateTime(2026, 11, target));
      expect(field(tester).text, '$target.11.2026');
      expectWheelAt(tester, target);
      expect(errors, isEmpty);
    });
  }

  testWidgets('прокрутка пальцем не обрывается на первом же дне', (tester) async {
    final changes = await open(tester);
    await tester.timedDrag(day(15), const Offset(0, -96), const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(changes.last.isAfter(DateTime(2026, 11, 16)), isTrue, reason: 'остановились на ${changes.last}');
    expectWheelAt(tester, changes.last.day);
    expect(tester.takeException(), isNull);
  });

  testWidgets('дата, заданная снаружи, двигает барабан, и выбор идёт от неё', (tester) async {
    final changes = await open(tester);
    await tester.tap(day(16));
    await tester.pumpAndSettle();

    field(tester).text = '05.03.2027';
    await tester.pumpAndSettle();
    expect(changes.last, DateTime(2027, 3, 5));
    expectWheelAt(tester, 5);

    // Возврат к дате открытия — тоже внешняя смена.
    field(tester).text = '15.11.2026';
    await tester.pumpAndSettle();
    expectWheelAt(tester, 15);

    await tester.tap(day(16));
    await tester.pumpAndSettle();
    expect(changes.last, DateTime(2026, 11, 16));
    expect(tester.takeException(), isNull);
  });
}
