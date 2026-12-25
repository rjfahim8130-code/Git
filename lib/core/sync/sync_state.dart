import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SyncStatus { idle, syncing, success, offline, error }

class SyncState {
  final SyncStatus status;
  final DateTime? lastSync;
  final String? message;
  final int syncedRepositories;
  const SyncState({this.status = SyncStatus.idle, this.lastSync, this.message, this.syncedRepositories = 0});
  SyncState copyWith({SyncStatus? status, DateTime? lastSync, String? message, int? syncedRepositories}) =>
      SyncState(status: status ?? this.status, lastSync: lastSync ?? this.lastSync,
        message: message ?? this.message, syncedRepositories: syncedRepositories ?? this.syncedRepositories);
}
