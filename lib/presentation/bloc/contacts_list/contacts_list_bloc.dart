import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/network/network_info.dart';
import '../../../domain/entities/contact.dart';
import '../../../domain/usecases/contacts_usecases.dart';
import 'contacts_list_event.dart';
import 'contacts_list_state.dart';

class ContactsListBloc extends Bloc<ContactsListEvent, ContactsListState> {
  final GetContactsUseCase getContactsUseCase;
  final SearchContactsUseCase searchContactsUseCase;
  final DeleteContactUseCase deleteContactUseCase;
  final NetworkInfo networkInfo;

  static const int _pageSize = 20;
  StreamSubscription<bool>? _networkSubscription;
  StreamSubscription<bool>? _syncSubscription;

  ContactsListBloc({
    required this.getContactsUseCase,
    required this.searchContactsUseCase,
    required this.deleteContactUseCase,
    required this.networkInfo,
  }) : super(ContactsListInitial()) {
    on<FetchContactsEvent>(_onFetchContacts);
    on<FetchNextPageEvent>(_onFetchNextPage);
    on<SearchContactsEvent>(_onSearchContacts);
    on<RefreshContactsEvent>(_onRefreshContacts);
    on<DeleteContactInListEvent>(_onDeleteContact);
    on<SyncStatusChangedEvent>(_onSyncStatusChanged);
    on<ConnectivityChangedEvent>(_onConnectivityChanged);

    _initSubscriptions();
  }

  void _initSubscriptions() {
    _networkSubscription = networkInfo.onConnectivityChanged.listen((isConnected) {
      add(ConnectivityChangedEvent(isConnected));
      if (isConnected) {
        add(const FetchContactsEvent(forceRefresh: true));
      }
    });
  }

  @override
  Future<void> close() {
    _networkSubscription?.cancel();
    _syncSubscription?.cancel();
    return super.close();
  }

  Future<void> _onFetchContacts(
    FetchContactsEvent event,
    Emitter<ContactsListState> emit,
  ) async {
    emit(ContactsListLoading());
    try {
      final isOffline = !await networkInfo.isConnected;
      final contacts = await getContactsUseCase(
        limit: _pageSize,
        skip: 0,
        forceRefresh: event.forceRefresh,
      );

      if (contacts.isEmpty) {
        emit(const ContactsListEmpty());
      } else {
        emit(
          ContactsListLoaded(
            contacts: contacts,
            hasReachedMax: contacts.length < _pageSize,
            isOffline: isOffline,
          ),
        );
      }
    } catch (e) {
      emit(ContactsListError(e.toString()));
    }
  }

  Future<void> _onFetchNextPage(
    FetchNextPageEvent event,
    Emitter<ContactsListState> emit,
  ) async {
    if (state is! ContactsListLoaded) return;
    final currentState = state as ContactsListLoaded;

    if (currentState.hasReachedMax || currentState.isFetchingNextPage) return;
    if (currentState.searchQuery.isNotEmpty) return;

    emit(currentState.copyWith(isFetchingNextPage: true));

    try {
      final nextContacts = await getContactsUseCase(
        limit: _pageSize,
        skip: currentState.contacts.length,
      );

      if (nextContacts.isEmpty) {
        emit(currentState.copyWith(hasReachedMax: true, isFetchingNextPage: false));
      } else {
        final updatedList = List<Contact>.from(currentState.contacts)..addAll(nextContacts);
        emit(
          currentState.copyWith(
            contacts: updatedList,
            hasReachedMax: nextContacts.length < _pageSize,
            isFetchingNextPage: false,
          ),
        );
      }
    } catch (_) {
      emit(currentState.copyWith(isFetchingNextPage: false));
    }
  }

  Future<void> _onSearchContacts(
    SearchContactsEvent event,
    Emitter<ContactsListState> emit,
  ) async {
    final isOffline = !await networkInfo.isConnected;
    if (event.query.trim().isEmpty) {
      add(const FetchContactsEvent());
      return;
    }

    emit(ContactsListLoading());
    try {
      final results = await searchContactsUseCase(event.query);
      if (results.isEmpty) {
        emit(ContactsListEmpty('No contacts found matching "${event.query}"'));
      } else {
        emit(
          ContactsListLoaded(
            contacts: results,
            hasReachedMax: true,
            searchQuery: event.query,
            isOffline: isOffline,
          ),
        );
      }
    } catch (e) {
      emit(ContactsListError(e.toString()));
    }
  }

  Future<void> _onRefreshContacts(
    RefreshContactsEvent event,
    Emitter<ContactsListState> emit,
  ) async {
    add(const FetchContactsEvent(forceRefresh: true));
  }

  Future<void> _onDeleteContact(
    DeleteContactInListEvent event,
    Emitter<ContactsListState> emit,
  ) async {
    if (state is! ContactsListLoaded) return;
    final currentState = state as ContactsListLoaded;

    // Optimistic UI update
    final updatedList = currentState.contacts.where((c) => c.id != event.id).toList();
    if (updatedList.isEmpty) {
      emit(const ContactsListEmpty());
    } else {
      emit(currentState.copyWith(contacts: updatedList));
    }

    try {
      await deleteContactUseCase(event.id);
    } catch (e) {
      // Revert if error occurs
      add(const FetchContactsEvent());
    }
  }

  void _onSyncStatusChanged(
    SyncStatusChangedEvent event,
    Emitter<ContactsListState> emit,
  ) {
    if (state is ContactsListLoaded) {
      final currentState = state as ContactsListLoaded;
      emit(currentState.copyWith(isSyncing: event.isSyncing));
    }
  }

  void _onConnectivityChanged(
    ConnectivityChangedEvent event,
    Emitter<ContactsListState> emit,
  ) {
    if (state is ContactsListLoaded) {
      final currentState = state as ContactsListLoaded;
      emit(currentState.copyWith(isOffline: !event.isConnected));
    }
  }
}
