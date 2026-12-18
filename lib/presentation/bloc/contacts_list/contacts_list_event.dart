import 'package:equatable/equatable.dart';

abstract class ContactsListEvent extends Equatable {
  const ContactsListEvent();

  @override
  List<Object?> get props => [];
}

class FetchContactsEvent extends ContactsListEvent {
  final bool forceRefresh;
  const FetchContactsEvent({this.forceRefresh = false});

  @override
  List<Object?> get props => [forceRefresh];
}

class FetchNextPageEvent extends ContactsListEvent {}

class SearchContactsEvent extends ContactsListEvent {
  final String query;
  const SearchContactsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class RefreshContactsEvent extends ContactsListEvent {}

class DeleteContactInListEvent extends ContactsListEvent {
  final int id;
  const DeleteContactInListEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class SyncStatusChangedEvent extends ContactsListEvent {
  final bool isSyncing;
  const SyncStatusChangedEvent(this.isSyncing);

  @override
  List<Object?> get props => [isSyncing];
}

class ConnectivityChangedEvent extends ContactsListEvent {
  final bool isConnected;
  const ConnectivityChangedEvent(this.isConnected);

  @override
  List<Object?> get props => [isConnected];
}
