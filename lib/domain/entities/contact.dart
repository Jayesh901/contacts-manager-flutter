import 'package:equatable/equatable.dart';
import 'sync_status.dart';

class Contact extends Equatable {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String? image;
  final String? company;
  final String? address;
  final SyncStatus syncStatus;
  final bool isLocalOnly;

  const Contact({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    this.image,
    this.company,
    this.address,
    this.syncStatus = SyncStatus.synced,
    this.isLocalOnly = false,
  });

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? 'Unnamed Contact' : name;
  }

  Contact copyWith({
    int? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? image,
    String? company,
    String? address,
    SyncStatus? syncStatus,
    bool? isLocalOnly,
  }) {
    return Contact(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      image: image ?? this.image,
      company: company ?? this.company,
      address: address ?? this.address,
      syncStatus: syncStatus ?? this.syncStatus,
      isLocalOnly: isLocalOnly ?? this.isLocalOnly,
    );
  }

  @override
  List<Object?> get props => [
        id,
        firstName,
        lastName,
        email,
        phone,
        image,
        company,
        address,
        syncStatus,
        isLocalOnly,
      ];
}
