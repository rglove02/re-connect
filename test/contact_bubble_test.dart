import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_connect/frontend/home_page/contact_bubble.dart';
import 'package:re_connect/models/contact.dart';

void main() {
  Future<void> show(WidgetTester tester, Contact contact) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: Center(child: ContactBubble(contact: contact))),
    ),
  );
  
  testWidgets('overdue contact are announced as overdue', (tester) async {
    await show(
      tester,
      const Contact(id: '1', name: 'Mom', tag: 'Family', isOverdue: true),
    );
    expect(find.bySemanticsLabel('Mom, Family, overdue'), findsOneWidget);
  });

  testWidgets('contacts on track are not', (tester) async {
    await show(tester, const Contact(id: '1', name: 'Mom', tag: 'Family'));
    expect(find.bySemanticsLabel('Mom, Family'), findsOneWidget);
  });
}