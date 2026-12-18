import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection.dart';
import '../../core/utils/debouncer.dart';
import '../bloc/contacts_list/contacts_list_bloc.dart';
import '../bloc/contacts_list/contacts_list_event.dart';
import '../bloc/contacts_list/contacts_list_state.dart';
import '../theme/theme_cubit.dart';
import '../widgets/contact_card.dart';
import '../widgets/empty_view.dart';
import '../widgets/error_view.dart';
import '../widgets/offline_banner.dart';

class ContactsListPage extends StatefulWidget {
  const ContactsListPage({super.key});

  @override
  State<ContactsListPage> createState() => _ContactsListPageState();
}

class _ContactsListPageState extends State<ContactsListPage> {
  late final ContactsListBloc _bloc;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer(delay: const Duration(milliseconds: 350));

  @override
  void initState() {
    super.initState();
    _bloc = ContactsListBloc(
      getContactsUseCase: sl(),
      searchContactsUseCase: sl(),
      deleteContactUseCase: sl(),
      networkInfo: sl(),
    )..add(const FetchContactsEvent());

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _debouncer.dispose();
    _bloc.close();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _bloc.add(FetchNextPageEvent());
    }
  }

  void _onSearchChanged(String query) {
    _debouncer.run(() {
      _bloc.add(SearchContactsEvent(query));
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4F46E5), Color(0xFF8B5CF6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.contacts_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Contacts',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 20,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    'Offline-First Manager',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Force Sync',
              onPressed: () {
                _bloc.add(const FetchContactsEvent(forceRefresh: true));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        ),
                        SizedBox(width: 12),
                        Text('Re-syncing with server...'),
                      ],
                    ),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              },
            ),
            IconButton(
              icon: Icon(
                context.watch<ThemeCubit>().state == ThemeMode.dark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
              ),
              tooltip: 'Toggle Theme',
              onPressed: () {
                context.read<ThemeCubit>().toggleTheme();
              },
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: Column(
          children: [
            BlocBuilder<ContactsListBloc, ContactsListState>(
              builder: (context, state) {
                if (state is ContactsListLoaded) {
                  return OfflineBanner(
                    isOffline: state.isOffline,
                    isSyncing: state.isSyncing,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  style: const TextStyle(fontSize: 15),
                  decoration: InputDecoration(
                    hintText: 'Search contacts by name, email, or phone...',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                    ),
                    prefixIcon: const Icon(Icons.search_rounded, size: 22),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.cancel_rounded, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              _bloc.add(const SearchContactsEvent(''));
                            },
                          )
                        : null,
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<ContactsListBloc, ContactsListState>(
                builder: (context, state) {
                  if (state is ContactsListLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: Color(0xFF4F46E5),
                      ),
                    );
                  }

                  if (state is ContactsListEmpty) {
                    return EmptyView(
                      message: state.message,
                      onRefresh: () {
                        _searchController.clear();
                        _bloc.add(const FetchContactsEvent(forceRefresh: true));
                      },
                    );
                  }

                  if (state is ContactsListError) {
                    return ErrorView(
                      message: state.message,
                      onRetry: () => _bloc.add(const FetchContactsEvent(forceRefresh: true)),
                    );
                  }

                  if (state is ContactsListLoaded) {
                    return RefreshIndicator(
                      color: const Color(0xFF4F46E5),
                      onRefresh: () async {
                        _bloc.add(RefreshContactsEvent());
                      },
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 80, top: 4),
                        itemCount: state.contacts.length + (state.isFetchingNextPage ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= state.contacts.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(strokeWidth: 2.5),
                                ),
                              ),
                            );
                          }

                          final contact = state.contacts[index];
                          return ContactCard(
                            contact: contact,
                            onTap: () async {
                              final result = await context.pushNamed(
                                'contact_detail',
                                pathParameters: {'id': contact.id.toString()},
                                extra: contact,
                              );
                              if (result == true) {
                                _bloc.add(const FetchContactsEvent());
                              }
                            },
                            onDelete: () => _confirmDelete(context, contact.id, contact.fullName),
                          );
                        },
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
        floatingActionButton: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFF4F46E5), Color(0xFF8B5CF6)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4F46E5).withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: FloatingActionButton.extended(
            elevation: 0,
            backgroundColor: Colors.transparent,
            onPressed: () async {
              final result = await context.pushNamed('contact_form');
              if (result == true) {
                _bloc.add(const FetchContactsEvent());
              }
            },
            icon: const Icon(Icons.add_rounded, color: Colors.white),
            label: const Text(
              'Add Contact',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, int id, String name) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
            ),
            const SizedBox(width: 12),
            const Text('Delete Contact'),
          ],
        ),
        content: Text('Are you sure you want to delete $name? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _bloc.add(DeleteContactInListEvent(id));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$name deleted'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

