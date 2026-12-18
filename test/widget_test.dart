import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:contant_management/domain/entities/contact.dart';
import 'package:contant_management/domain/entities/sync_status.dart';
import 'package:contant_management/presentation/widgets/contact_card.dart';

void main() {
  testWidgets('App Widget Smoke Test', (WidgetTester tester) async {
    const contact = Contact(
      id: 1,
      firstName: 'Test',
      lastName: 'User',
      email: 'test@example.com',
      phone: '+123456789',
      syncStatus: SyncStatus.synced,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ContactCard(
            contact: contact,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Test User'), findsOneWidget);
    expect(find.text('test@example.com'), findsOneWidget);
  });
}
