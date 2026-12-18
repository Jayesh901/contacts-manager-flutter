import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:contant_management/domain/entities/contact.dart';
import 'package:contant_management/domain/entities/sync_status.dart';
import 'package:contant_management/presentation/widgets/contact_card.dart';
import 'package:contant_management/presentation/widgets/sync_badge.dart';

void main() {
  testWidgets('ContactCard renders contact details correctly', (WidgetTester tester) async {
    const contact = Contact(
      id: 1,
      firstName: 'Jane',
      lastName: 'Doe',
      email: 'jane@example.com',
      phone: '+1122334455',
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

    expect(find.text('Jane Doe'), findsOneWidget);
    expect(find.text('jane@example.com'), findsOneWidget);
    expect(find.text('+1122334455'), findsOneWidget);
    expect(find.byType(SyncBadge), findsOneWidget);
  });
}
