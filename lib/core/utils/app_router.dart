import 'package:go_router/go_router.dart';

import '../../domain/entities/contact.dart';
import '../../presentation/pages/contact_detail_page.dart';
import '../../presentation/pages/contact_form_page.dart';
import '../../presentation/pages/contacts_list_page.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'contacts_list',
        builder: (context, state) => const ContactsListPage(),
      ),
      GoRoute(
        path: '/detail/:id',
        name: 'contact_detail',
        builder: (context, state) {
          final id = int.parse(state.pathParameters['id']!);
          final contact = state.extra as Contact?;
          return ContactDetailPage(contactId: id, initialContact: contact);
        },
      ),
      GoRoute(
        path: '/form',
        name: 'contact_form',
        builder: (context, state) {
          final contact = state.extra as Contact?;
          return ContactFormPage(contactToEdit: contact);
        },
      ),
    ],
  );
}
