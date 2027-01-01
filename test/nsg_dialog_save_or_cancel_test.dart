import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:nsg_controls/nsg_button.dart';
import 'package:nsg_controls/widgets/nsg_dialog_save_or_cancel.dart';

void main() {
  late Future<bool?> answer;

  Future<void> openDialog(WidgetTester tester) async {
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold(body: Text('список'))));
    late BuildContext formContext;
    Get.to<void>(
      () => Builder(
        builder: (context) {
          formContext = context;
          return const Scaffold(body: Text('форма'));
        },
      ),
    );
    await tester.pumpAndSettle();
    answer = NsgDialogSaveOrCancel.saveOrCancel(formContext);
    await tester.pumpAndSettle();
  }

  Future<void> expectFormStays(WidgetTester tester, bool? expected) async {
    await tester.pumpAndSettle();
    expect(await answer, expected);
    expect(find.byType(NsgButton), findsNothing);
    expect(find.text('форма'), findsOneWidget);
  }

  testWidgets('галочка закрывает только окно', (tester) async {
    await openDialog(tester);
    await tester.tap(find.widgetWithIcon(IconButton, Icons.check));
    await expectFormStays(tester, true);
  });

  testWidgets('стрелка оставляет форму', (tester) async {
    await openDialog(tester);
    await tester.tap(find.widgetWithIcon(IconButton, Icons.arrow_back_ios_new));
    await expectFormStays(tester, null);
  });

  testWidgets('«Выйти без сохранения» отдаёт false, форму закрывает вызывающий', (tester) async {
    await openDialog(tester);
    await tester.tap(find.byType(NsgButton));
    await expectFormStays(tester, false);
  });
}
