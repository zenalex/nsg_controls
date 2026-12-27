// Приложение может задать свои заголовок и текст окна ошибки, например назвать
// обрыв связи словами вместо «ERROR 1» (NSG-SOFT/futbolista-tasks#6130).
// Без подстановки окно прежнее.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:nsg_controls/widgets/nsg_error_widget.dart';
import 'package:nsg_data/nsg_data.dart';

void main() {
  tearDown(NsgErrorWidget.resetTexts);

  final lost = NsgApiException(NsgApiError(code: 1, message: 'Internet connection error'));
  final refusal = NsgApiException(NsgApiError(code: 403, message: 'Not enough rights'));

  Future<void> open(WidgetTester tester, Exception error, {bool full = true}) async {
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold(body: SizedBox.shrink())));
    await tester.pumpAndSettle();
    // Фьюча завершится только при закрытии диалога — не ждём её.
    unawaited(NsgErrorWidget.showError(error, showFullError: full));
    await tester.pumpAndSettle();
  }

  ({String title, String message})? resolve(Exception ex) =>
      ex is NsgApiException && ex.error.code == 1 ? (title: 'Offline', message: 'Check the network') : null;

  testWidgets('без подстановки окно прежнее', (tester) async {
    await open(tester, lost);
    expect(find.textContaining('Internet connection error'), findsOneWidget);
  });

  for (final full in [true, false]) {
    testWidgets('подстановка меняет заголовок и текст, full=$full', (tester) async {
      NsgErrorWidget.errorTextResolver = resolve;
      await open(tester, lost, full: full);
      expect(find.textContaining('Check the network'), findsOneWidget);
      expect(find.textContaining('Internet connection error'), findsNothing);
      expect(lost.error.message, 'Internet connection error');
    });
  }

  testWidgets('null от подстановки оставляет ошибку как есть', (tester) async {
    NsgErrorWidget.errorTextResolver = resolve;
    await open(tester, refusal);
    expect(find.textContaining('Not enough rights'), findsOneWidget);
  });

  testWidgets('сбой подстановки не скрывает ошибку', (tester) async {
    NsgErrorWidget.errorTextResolver = (_) => throw StateError('resolver');
    await open(tester, refusal);
    expect(find.textContaining('Not enough rights'), findsOneWidget);
  });
}
