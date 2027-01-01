import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:nsg_controls/dropdown/nsg_dropdown_menu.dart';
import 'package:nsg_controls/dropdown/nsg_dropdown_menu_item.dart';
import 'package:nsg_controls/nsg_controls.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    ControlOptions.instance = ControlOptions(
      appMinWidth: 320,
      appMaxWidth: 1920,
    );
  });
  tearDown(Get.reset);

  late BuildContext owner;
  Future<void> page(WidgetTester tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) {
              owner = context;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1));
  }

  NsgDropdownMenu open(String text) {
    final menu = NsgDropdownMenu(
      context: owner,
      widgetList: () => [NsgDropdownMenuItem(text: text)],
    );
    menu.showOverlay(onSelect: (_, _) {}, offset: const Offset(20, 20));
    return menu;
  }

  testWidgets('closes the open menu, then reports none', (tester) async {
    await page(tester);
    expect(NsgDropdownMenu.closeTop(), isFalse);
    open('menu');
    await tester.pumpAndSettle();
    expect(find.text('menu'), findsOneWidget);

    expect(NsgDropdownMenu.closeTop(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('menu'), findsNothing);
    expect(NsgDropdownMenu.closeTop(), isFalse);
  });

  testWidgets('hideOverlay and closeTop do not remove the entry twice', (
    tester,
  ) async {
    await page(tester);
    final menu = open('menu');
    await tester.pumpAndSettle();
    expect(NsgDropdownMenu.closeTop(), isTrue);
    menu.hideOverlay();
    await tester.pumpAndSettle();

    final other = open('other');
    await tester.pumpAndSettle();
    other.hideOverlay();
    expect(NsgDropdownMenu.closeTop(), isFalse);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('resize dismisses an overlay only once', (tester) async {
    await page(tester);
    final menu = open('menu');
    await tester.pumpAndSettle();
    addTearDown(tester.view.resetPhysicalSize);
    tester.view.physicalSize = const Size(650, 400);
    await tester.pumpAndSettle();
    menu.hideOverlay();
    expect(NsgDropdownMenu.closeTop(), isFalse);
    expect(find.text('menu'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a menu closed by a tap outside is forgotten', (tester) async {
    await page(tester);
    open('menu');
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(700, 500));
    await tester.pumpAndSettle();
    expect(find.text('menu'), findsNothing);
    expect(NsgDropdownMenu.closeTop(), isFalse);
  });
}
