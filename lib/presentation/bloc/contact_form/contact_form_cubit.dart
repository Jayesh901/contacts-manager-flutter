import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/contact.dart';
import '../../../domain/usecases/contacts_usecases.dart';
import 'contact_form_state.dart';

class ContactFormCubit extends Cubit<ContactFormState> {
  final CreateContactUseCase createContactUseCase;
  final UpdateContactUseCase updateContactUseCase;

  ContactFormCubit({
    required this.createContactUseCase,
    required this.updateContactUseCase,
  }) : super(ContactFormInitial());

  Future<void> saveContact({
    required Contact contact,
    required bool isEdit,
  }) async {
    if (state is ContactFormSubmitting) return; // Prevent double-tap submission

    emit(ContactFormSubmitting());

    try {
      if (isEdit) {
        await updateContactUseCase(contact);
        emit(const ContactFormSuccess('Contact updated successfully'));
      } else {
        await createContactUseCase(contact);
        emit(const ContactFormSuccess('Contact created successfully'));
      }
    } catch (e) {
      emit(ContactFormError(e.toString()));
    }
  }
}
