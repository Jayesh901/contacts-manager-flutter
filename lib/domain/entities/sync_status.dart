enum SyncStatus {
  synced,
  pending,
  failed;

  String toMap() => name;

  static SyncStatus fromMap(String value) {
    return SyncStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SyncStatus.synced,
    );
  }
}
