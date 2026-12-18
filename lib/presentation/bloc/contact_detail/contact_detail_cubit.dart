import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/contact.dart';
import '../../../domain/repositories/contacts_repository.dart';
import '../../../domain/usecases/contacts_usecases.dart';

abstract class ContactDetailState extends Equatable {
  const ContactDetailState();
  @override
  List<Object?> get props => [];
}

class ContactDetailInitial extends ContactDetailState {}

class ContactDetailLoading extends ContactDetailState {}

class ContactDetailLoaded extends ContactDetailState {
  final Contact contact;
  const ContactDetailLoaded(this.contact);

  @override
  List<Object?> get props => [contact];
}

class ContactDetailDeleted extends ContactDetailState {}

class ContactDetailError extends ContactDetailState {
  final String message;
  const ContactDetailError(this.message);

  @override
  List<Object?> get props => [message];
}

class ContactDetailCubit extends Cubit<ContactDetailState> {
  final ContactsRepository repository;
  final DeleteContactUseCase deleteContactUseCase;

  ContactDetailCubit({
    required this.repository,
    required this.deleteContactUseCase,
  }) : super(ContactDetailInitial());

  void setContact(Contact contact) {
    emit(ContactDetailLoaded(contact));
  }

  Future<void> loadContact(int id) async {
    emit(ContactDetailLoading());
    try {
      final contact = await repository.getContactById(id);
      if (contact != null) {
        emit(ContactDetailLoaded(contact));
      } else {
        emit(const ContactDetailError('Contact not found'));
      }
    } catch (e) {
      emit(ContactDetailError(e.toString()));
    }
  }

  Future<void> deleteContact(int id) async {
    try {
      await deleteContactUseCase(id);
      emit(ContactDetailDeleted());
    } catch (e) {
      emit(ContactDetailError(e.toString()));
    }
  }
}
