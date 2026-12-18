import '../../domain/entities/contact.dart';
import '../../domain/entities/sync_status.dart';

class ContactModel extends Contact {
  const ContactModel({
    required super.id,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.phone,
    super.image,
    super.company,
    super.address,
    super.syncStatus = SyncStatus.synced,
    super.isLocalOnly = false,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    String? comp;
    if (json['company'] != null && json['company'] is Map) {
      comp = json['company']['name'] as String?;
    } else if (json['company'] is String) {
      comp = json['company'] as String?;
    }

    String? addr;
    if (json['address'] != null && json['address'] is Map) {
      final aMap = json['address'] as Map;
      addr = '${aMap['address'] ?? ''}, ${aMap['city'] ?? ''}'.trim();
      if (addr.startsWith(',')) addr = addr.substring(1).trim();
      if (addr.endsWith(',')) addr = addr.substring(0, addr.length - 1).trim();
    } else if (json['address'] is String) {
      addr = json['address'] as String?;
    }

    return ContactModel(
      id: json['id'] as int? ?? DateTime.now().millisecondsSinceEpoch,
      firstName: json['firstName'] as String? ?? json['first_name'] as String? ?? '',
      lastName: json['lastName'] as String? ?? json['last_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      image: json['image'] as String? ?? json['avatar'] as String?,
      company: comp,
      address: addr,
      syncStatus: SyncStatus.synced,
      isLocalOnly: false,
    );
  }

  factory ContactModel.fromMap(Map<String, dynamic> map) {
    return ContactModel(
      id: map['id'] as int,
      firstName: map['firstName'] as String? ?? '',
      lastName: map['lastName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      image: map['image'] as String?,
      company: map['company'] as String?,
      address: map['address'] as String?,
      syncStatus: SyncStatus.fromMap(map['syncStatus'] as String? ?? 'synced'),
      isLocalOnly: (map['isLocalOnly'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'image': image,
      'company': company,
      'address': address,
      'syncStatus': syncStatus.toMap(),
      'isLocalOnly': isLocalOnly ? 1 : 0,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'phone': phone,
      'image': image,
      'company': company,
      'address': address,
    };
  }

  factory ContactModel.fromEntity(Contact contact) {
    return ContactModel(
      id: contact.id,
      firstName: contact.firstName,
      lastName: contact.lastName,
      email: contact.email,
      phone: contact.phone,
      image: contact.image,
      company: contact.company,
      address: contact.address,
      syncStatus: contact.syncStatus,
      isLocalOnly: contact.isLocalOnly,
    );
  }
}
