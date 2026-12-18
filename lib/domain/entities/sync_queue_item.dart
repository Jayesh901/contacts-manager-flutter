import 'package:equatable/equatable.dart';

enum SyncOperation { create, update, delete }

class SyncQueueItem extends Equatable {
  final int? id;
  final int contactId;
  final SyncOperation operation;
  final String payloadJson;
  final DateTime createdAt;
  final int retryCount;
  final String? lastError;

  const SyncQueueItem({
    this.id,
    required this.contactId,
    required this.operation,
    required this.payloadJson,
    required this.createdAt,
    this.retryCount = 0,
    this.lastError,
  });

  SyncQueueItem copyWith({
    int? id,
    int? contactId,
    SyncOperation? operation,
    String? payloadJson,
    DateTime? createdAt,
    int? retryCount,
    String? lastError,
  }) {
    return SyncQueueItem(
      id: id ?? this.id,
      contactId: contactId ?? this.contactId,
      operation: operation ?? this.operation,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  List<Object?> get props => [
        id,
        contactId,
        operation,
        payloadJson,
        createdAt,
        retryCount,
        lastError,
      ];
}
