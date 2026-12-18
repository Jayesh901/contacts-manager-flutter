import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection.dart';
import '../../core/utils/country_code.dart';
import '../../core/utils/validators.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/sync_status.dart';
import '../bloc/contact_form/contact_form_cubit.dart';
import '../bloc/contact_form/contact_form_state.dart';

class ContactFormPage extends StatefulWidget {
  final Contact? contactToEdit;

  const ContactFormPage({
    super.key,
    this.contactToEdit,
  });

  @override
  State<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends State<ContactFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final ContactFormCubit _cubit;

  late final TextEditingController _firstNameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _companyController;
  late final TextEditingController _addressController;

  late CountryCode _selectedCountry;

  bool get isEdit => widget.contactToEdit != null;

  @override
  void initState() {
    super.initState();
    _cubit = ContactFormCubit(
      createContactUseCase: sl(),
      updateContactUseCase: sl(),
    );

    final initialPhone = widget.contactToEdit?.phone ?? '';
    _selectedCountry = CountryCode.parsePhoneNumber(initialPhone);
    final rawNumber = CountryCode.extractRawNumber(initialPhone, _selectedCountry);

    _firstNameController = TextEditingController(text: widget.contactToEdit?.firstName ?? '');
    _lastNameController = TextEditingController(text: widget.contactToEdit?.lastName ?? '');
    _emailController = TextEditingController(text: widget.contactToEdit?.email ?? '');
    _phoneController = TextEditingController(text: rawNumber);
    _companyController = TextEditingController(text: widget.contactToEdit?.company ?? '');
    _addressController = TextEditingController(text: widget.contactToEdit?.address ?? '');
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _addressController.dispose();
    _cubit.close();
    super.dispose();
  }

  void _showCountryPicker() {
    String searchQuery = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final filteredCountries = CountryCode.countries.where((c) {
              final query = searchQuery.toLowerCase();
              return c.name.toLowerCase().contains(query) ||
                  c.dialCode.contains(query) ||
                  c.code.toLowerCase().contains(query);
            }).toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.7,
              minChildSize: 0.4,
              maxChildSize: 0.9,
              builder: (_, scrollController) {
                return Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Select Country Code',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        decoration: InputDecoration(
                          hintText: 'Search country or code...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onChanged: (val) {
                          setModalState(() {
                            searchQuery = val;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.separated(
                          controller: scrollController,
                          itemCount: filteredCountries.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, index) {
                            final country = filteredCountries[index];
                            final isSelected = country.code == _selectedCountry.code;

                            return ListTile(
                              leading: Text(country.flag, style: const TextStyle(fontSize: 24)),
                              title: Text(country.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                              subtitle: Text(
                                '${country.dialCode} • Max ${country.maxDigits} digits',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                              trailing: isSelected
                                  ? const Icon(Icons.check_circle_rounded, color: Color(0xFF4F46E5))
                                  : Text(country.dialCode, style: const TextStyle(fontWeight: FontWeight.bold)),
                              onTap: () {
                                setState(() {
                                  _selectedCountry = country;
                                  // Trim current text if it exceeds new country max digits
                                  if (_phoneController.text.length > country.maxDigits) {
                                    _phoneController.text = _phoneController.text.substring(0, country.maxDigits);
                                  }
                                });
                                Navigator.pop(context);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    final rawPhone = _phoneController.text.trim();
    final formattedPhone = '${_selectedCountry.dialCode} $rawPhone';

    final contact = Contact(
      id: widget.contactToEdit?.id ?? DateTime.now().millisecondsSinceEpoch,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      phone: formattedPhone,
      company: _companyController.text.trim().isEmpty ? null : _companyController.text.trim(),
      address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
      image: widget.contactToEdit?.image,
      syncStatus: widget.contactToEdit?.syncStatus ?? SyncStatus.pending,
      isLocalOnly: widget.contactToEdit?.isLocalOnly ?? true,
    );

    _cubit.saveContact(contact: contact, isEdit: isEdit);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ContactFormCubit, ContactFormState>(
        listener: (context, state) {
          if (state is ContactFormSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
            context.pop(true);
          } else if (state is ContactFormError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: const Color(0xFFEF4444),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        },
        builder: (context, state) {
          final isSubmitting = state is ContactFormSubmitting;

          return Scaffold(
            appBar: AppBar(
              title: Text(isEdit ? 'Edit Contact' : 'New Contact'),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Avatar Card
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: isDark
                                ? [const Color(0xFF4F46E5), const Color(0xFF8B5CF6)]
                                : [const Color(0xFFEEF2FF), const Color(0xFFE0E7FF)],
                          ),
                        ),
                        child: Icon(
                          isEdit ? Icons.edit_rounded : Icons.person_add_alt_1_rounded,
                          size: 36,
                          color: isDark ? Colors.white : const Color(0xFF4F46E5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Inputs Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _firstNameController,
                              decoration: const InputDecoration(
                                labelText: 'First Name *',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                              validator: Validators.validateName,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _lastNameController,
                              decoration: const InputDecoration(
                                labelText: 'Last Name',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email Address *',
                                prefixIcon: Icon(Icons.mail_outline_rounded),
                              ),
                              validator: Validators.validateEmail,
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 14),

                            // Phone Number input with Country Picker & Strict Digit Limiter
                            TextFormField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(_selectedCountry.maxDigits),
                              ],
                              decoration: InputDecoration(
                                labelText: 'Phone Number (${_selectedCountry.maxDigits} digits) *',
                                prefixIcon: InkWell(
                                  onTap: _showCountryPicker,
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                    margin: const EdgeInsets.only(right: 8),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(_selectedCountry.flag, style: const TextStyle(fontSize: 20)),
                                        const SizedBox(width: 4),
                                        Text(
                                          _selectedCountry.dialCode,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const Icon(Icons.arrow_drop_down_rounded, size: 20),
                                      ],
                                    ),
                                  ),
                                ),
                                helperText: '${_phoneController.text.length}/${_selectedCountry.maxDigits} digits (${_selectedCountry.name})',
                              ),
                              onChanged: (_) {
                                setState(() {}); // Refresh counter indicator
                              },
                              validator: (val) => Validators.validateCountryPhone(val, _selectedCountry),
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _companyController,
                              decoration: const InputDecoration(
                                labelText: 'Company (Optional)',
                                prefixIcon: Icon(Icons.business_outlined),
                              ),
                              textInputAction: TextInputAction.next,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _addressController,
                              maxLines: 2,
                              decoration: const InputDecoration(
                                labelText: 'Address (Optional)',
                                prefixIcon: Icon(Icons.location_on_outlined),
                              ),
                              textInputAction: TextInputAction.done,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Submit Button
                    Container(
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4F46E5), Color(0xFF8B5CF6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF4F46E5).withValues(alpha: 0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: isSubmitting ? null : _submitForm,
                        child: isSubmitting
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                              )
                            : Text(
                                isEdit ? 'Update Contact' : 'Save Contact',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}


