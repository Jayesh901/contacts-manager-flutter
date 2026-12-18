import 'package:equatable/equatable.dart';
import '../../../domain/entities/contact.dart';

abstract class ContactsListState extends Equatable {
  const ContactsListState();

  @override
  List<Object?> get props => [];
}

class ContactsListInitial extends ContactsListState {}

class ContactsListLoading extends ContactsListState {}

class ContactsListLoaded extends ContactsListState {
  final List<Contact> contacts;
  final bool hasReachedMax;
  final bool isFetchingNextPage;
  final String searchQuery;
  final bool isOffline;
  final bool isSyncing;

  const ContactsListLoaded({
    required this.contacts,
    this.hasReachedMax = false,
    this.isFetchingNextPage = false,
    this.searchQuery = '',
    this.isOffline = false,
    this.isSyncing = false,
  });

  ContactsListLoaded copyWith({
    List<Contact>? contacts,
    bool? hasReachedMax,
    bool? isFetchingNextPage,
    String? searchQuery,
    bool? isOffline,
    bool? isSyncing,
  }) {
    return ContactsListLoaded(
      contacts: contacts ?? this.contacts,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isFetchingNextPage: isFetchingNextPage ?? this.isFetchingNextPage,
      searchQuery: searchQuery ?? this.searchQuery,
      isOffline: isOffline ?? this.isOffline,
      isSyncing: isSyncing ?? this.isSyncing,
    );
  }

  @override
  List<Object?> get props => [
        contacts,
        hasReachedMax,
        isFetchingNextPage,
        searchQuery,
        isOffline,
        isSyncing,
      ];
}

class ContactsListEmpty extends ContactsListState {
  final String message;
  const ContactsListEmpty([this.message = 'No contacts found']);

  @override
  List<Object?> get props => [message];
}

class ContactsListError extends ContactsListState {
  final String message;
  const ContactsListError(this.message);

  @override
  List<Object?> get props => [message];
}
