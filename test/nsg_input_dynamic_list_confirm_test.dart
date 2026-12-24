import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nsg_controls/nsg_controls.dart';
import 'package:nsg_data/nsg_data.dart';

class _Record extends NsgDataItem {
  @override
  String get typeName => 'DynamicListConfirmTestRecord';

  @override
  void initialize() {
    addField(NsgDataStringField('id'), primaryKey: true);
    addField(NsgDataStringField('choice'));
  }

  @override
  NsgDataItem getNewObject() => _Record();
}

void main() {
  testWidgets('confirm without a dynamic list choice preserves the field', (tester) async {
    NsgDataClient.client.registerDataItem(_Record());
    final record = _Record()..newRecord();
    record.setFieldValue('choice', 'Previous value');
    var completions = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NsgInput(
            dataItem: record,
            fieldName: 'choice',
            inputType: NsgInputType.dynamicList,
            dynamicList: const ['First option', 'Second option'],
            label: 'Choice',
            onEditingComplete: (_, _) => completions++,
          ),
        ),
      ),
    );
    final input = find.ancestor(of: find.byType(TextFormField), matching: find.byType(InkWell)).first;
    await tester.tap(input);
    await tester.pumpAndSettle();
    expect(find.text('First option'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.check).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(record.getFieldValue('choice'), 'Previous value');
    expect(completions, 0);

    await tester.tap(input);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second option'));
    await tester.tap(find.byIcon(Icons.check).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(record.getFieldValue('choice'), 'Second option');
    expect(completions, 1);
  });
}
