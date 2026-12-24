// Режим пароля в NsgInput (NSG-SOFT/futbolista-tasks#5989).
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nsg_controls/nsg_controls.dart';
import 'package:nsg_data/nsg_data.dart';

class _User extends NsgDataItem {
  @override
  String get typeName => 'PasswordFieldUser';

  @override
  void initialize() {
    addField(NsgDataStringField('id'), primaryKey: true);
    addField(NsgDataStringField('password'));
  }

  @override
  NsgDataItem getNewObject() => _User();
}

void main() {
  setUpAll(() => NsgDataClient.client.registerDataItem(_User()));

  final show = find.byIcon(Icons.visibility_outlined);
  final hide = find.byIcon(Icons.visibility_off_outlined);
  TextField field(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField));

  late StateSetter rebuild;
  Future<void> pump(WidgetTester tester, NsgInput Function() input) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            rebuild = setState;
            return Column(children: [input()]);
          },
        ),
      ),
    ),
  );

  testWidgets('пароль скрыт, кнопка показывает и прячет, значение не меняется', (tester) async {
    final user = _User();
    await pump(tester, () => NsgInput(label: 'Пароль', dataItem: user, fieldName: 'password', password: true));
    await tester.enterText(find.byType(TextField), 'Secret 1');
    await tester.pump();
    expect(field(tester).obscureText, isTrue);
    expect(tester.widget<IconButton>(find.byType(IconButton)).tooltip, 'Show password');

    await tester.tap(show);
    await tester.pump();
    expect(field(tester).obscureText, isFalse);
    expect(tester.widget<IconButton>(find.byType(IconButton)).tooltip, 'Hide password');
    expect(user['password'], 'Secret 1');

    await tester.tap(hide);
    await tester.pump();
    expect(field(tester).obscureText, isTrue);
    expect(field(tester).controller!.text, 'Secret 1');
    expect(user['password'], 'Secret 1');
  });

  testWidgets('кнопка и перерисовка не сбрасывают фокус, курсор и показ', (tester) async {
    final user = _User();
    await pump(tester, () => NsgInput(label: 'Пароль', dataItem: user, fieldName: 'password', password: true));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Secret');
    field(tester).controller!.selection = const TextSelection.collapsed(offset: 3);
    await tester.pump();

    // Мышь: на компьютере нажатие вне поля снимает фокус, кнопка — часть поля.
    final mouse = await tester.startGesture(tester.getCenter(show), kind: PointerDeviceKind.mouse);
    await mouse.up();
    await tester.pumpAndSettle();
    rebuild(() {});
    await tester.pumpAndSettle();

    expect(field(tester).obscureText, isFalse);
    expect(field(tester).focusNode!.hasFocus, isTrue);
    expect(field(tester).controller!.text, 'Secret');
    expect(field(tester).controller!.selection, const TextSelection.collapsed(offset: 3));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('автозамена, подсказки и очистка выключены, строка одна', (tester) async {
    final user = _User()..['password'] = 'Secret';
    await pump(
      tester,
      () => NsgInput(
        label: 'Пароль',
        dataItem: user,
        fieldName: 'password',
        password: true,
        maxLines: 4,
        minLines: 2,
        textCapitalization: TextCapitalization.sentences,
        autofillHints: const [AutofillHints.newPassword],
      ),
    );
    final f = field(tester);
    expect((f.autocorrect, f.enableSuggestions, f.maxLines, f.minLines), (false, false, 1, 1));
    expect(f.textCapitalization, TextCapitalization.none);
    expect(f.autofillHints, [AutofillHints.newPassword]);
    expect(find.byIcon(Icons.close_outlined), findsNothing);
  });

  testWidgets('другой объект в том же поле снова скрыт', (tester) async {
    var user = _User()..['password'] = 'first';
    await pump(tester, () => NsgInput(label: 'Пароль', dataItem: user, fieldName: 'password', password: true));
    await tester.tap(show);
    await tester.pump();
    expect(field(tester).obscureText, isFalse);
    rebuild(() => user = _User()..['password'] = 'second');
    await tester.pump();
    expect(field(tester).obscureText, isTrue);
  });

  testWidgets('обычное поле прежнее, поле пароля той же высоты и с той же ошибкой', (tester) async {
    final user = _User()..['password'] = 'Secret';
    await pump(tester, () => NsgInput(label: 'Имя', dataItem: user, fieldName: 'password', validateText: 'Ошибка'));
    final plain = field(tester);
    expect((plain.obscureText, plain.autocorrect, plain.enableSuggestions, plain.autofillHints), (false, true, true, null));
    expect(find.byType(IconButton), findsNothing);
    expect(find.byIcon(Icons.close_outlined), findsOneWidget);
    final height = tester.getSize(find.byType(TextField)).height;

    await pump(tester, () => NsgInput(label: 'Имя', dataItem: user, fieldName: 'password', validateText: 'Ошибка', password: true));
    expect(tester.getSize(find.byType(TextField)).height, height);
    expect(find.text('Ошибка'), findsOneWidget);
    expect(field(tester).decoration!.enabledBorder, plain.decoration!.enabledBorder);
  });
}
