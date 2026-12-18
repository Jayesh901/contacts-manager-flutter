import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/injection.dart';
import '../../domain/entities/contact.dart';
import '../bloc/contact_detail/contact_detail_cubit.dart';
import '../widgets/sync_badge.dart';

class ContactDetailPage extends StatefulWidget {
  final int contactId;
  final Contact? initialContact;

  const ContactDetailPage({
    super.key,
    required this.contactId,
    this.initialContact,
  });

  @override
  State<ContactDetailPage> createState() => _ContactDetailPageState();
}

class _ContactDetailPageState extends State<ContactDetailPage> {
  late final ContactDetailCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = ContactDetailCubit(
      repository: sl(),
      deleteContactUseCase: sl(),
    );

    if (widget.initialContact != null) {
      _cubit.setContact(widget.initialContact!);
    } else {
      _cubit.loadContact(widget.contactId);
    }
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ContactDetailCubit, ContactDetailState>(
        listener: (context, state) {
          if (state is ContactDetailDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Contact deleted successfully'),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
            context.pop(true);
          } else if (state is ContactDetailError) {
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
          return Scaffold(
            appBar: AppBar(
              title: const Text('Contact Profile'),
              actions: [
                if (state is ContactDetailLoaded) ...[
                  IconButton(
                    icon: const Icon(Icons.edit_rounded),
                    tooltip: 'Edit Contact',
                    onPressed: () async {
                      final result = await context.pushNamed(
                        'contact_form',
                        extra: state.contact,
                      );
                      if (result == true) {
                        _cubit.loadContact(widget.contactId);
                      }
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
                    tooltip: 'Delete Contact',
                    onPressed: () => _confirmDelete(context, state.contact),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
            body: _buildBody(context, state, isDark),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, ContactDetailState state, bool isDark) {
    if (state is ContactDetailLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF4F46E5)),
      );
    }

    if (state is ContactDetailError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 64, color: Color(0xFFEF4444)),
            const SizedBox(height: 16),
            Text(state.message, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _cubit.loadContact(widget.contactId),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (state is ContactDetailLoaded) {
      final contact = state.contact;
      final initials = _getInitials(contact.fullName);

      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            // Header Profile Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF4F46E5), Color(0xFF8B5CF6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4F46E5).withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: (contact.image != null && contact.image!.isNotEmpty)
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(45),
                            child: Image.network(
                              contact.image!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Center(
                                child: Text(
                                  initials,
                                  style: const TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              initials,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    contact.fullName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  SyncBadge(status: contact.syncStatus),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Profile Information Cards
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildDetailTile(
                      context,
                      icon: Icons.mail_rounded,
                      iconBgColor: const Color(0xFF4F46E5),
                      title: 'Email Address',
                      value: contact.email.isNotEmpty ? contact.email : 'Not specified',
                      isDark: isDark,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Divider(height: 1),
                    ),
                    _buildDetailTile(
                      context,
                      icon: Icons.phone_rounded,
                      iconBgColor: const Color(0xFF10B981),
                      title: 'Phone Number',
                      value: contact.phone.isNotEmpty ? contact.phone : 'Not specified',
                      isDark: isDark,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Divider(height: 1),
                    ),
                    _buildDetailTile(
                      context,
                      icon: Icons.business_rounded,
                      iconBgColor: const Color(0xFF8B5CF6),
                      title: 'Company / Organization',
                      value: (contact.company != null && contact.company!.trim().isNotEmpty)
                          ? contact.company!
                          : 'Not specified',
                      isDark: isDark,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Divider(height: 1),
                    ),
                    _buildDetailTile(
                      context,
                      icon: Icons.location_on_rounded,
                      iconBgColor: const Color(0xFFF59E0B),
                      title: 'Location Address',
                      value: (contact.address != null && contact.address!.trim().isNotEmpty)
                          ? contact.address!
                          : 'Not specified',
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildDetailTile(
    BuildContext context, {
    required IconData icon,
    required Color iconBgColor,
    required String title,
    required String value,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBgColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconBgColor, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'C';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }

  void _confirmDelete(BuildContext context, Contact contact) {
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
        content: Text('Are you sure you want to delete ${contact.fullName}?'),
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
              _cubit.deleteContact(contact.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

