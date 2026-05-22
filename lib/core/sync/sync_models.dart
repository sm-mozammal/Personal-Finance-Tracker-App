import 'package:equatable/equatable.dart';

enum SyncOperation { create, update, delete }

class QueuedWrite extends Equatable {
  final String id;
  final SyncOperation operation;
  final Map<String, dynamic> payload;
  final DateTime queuedAt;
  final int attempts;
  final DateTime? lastTriedAt;

  const QueuedWrite({
    required this.id,
    required this.operation,
    required this.payload,
    required this.queuedAt,
    this.attempts = 0,
    this.lastTriedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'operation': operation.name,
      'payload': payload,
      'queuedAt': queuedAt.toIso8601String(),
      'attempts': attempts,
      'lastTriedAt': lastTriedAt?.toIso8601String(),
    };
  }

  factory QueuedWrite.fromJson(Map<String, dynamic> json) {
    return QueuedWrite(
      id: json['id'] as String,
      operation: SyncOperation.values.firstWhere(
        (value) => value.name == json['operation'],
      ),
      payload: Map<String, dynamic>.from(json['payload'] as Map),
      queuedAt: DateTime.parse(json['queuedAt'] as String),
      attempts: json['attempts'] as int? ?? 0,
      lastTriedAt:
          json['lastTriedAt'] == null
              ? null
              : DateTime.parse(json['lastTriedAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
    id,
    operation,
    payload,
    queuedAt,
    attempts,
    lastTriedAt,
  ];
}

class SyncDiffResult extends Equatable {
  final List<QueuedWrite> pendingWrites;

  const SyncDiffResult({required this.pendingWrites});

  @override
  List<Object?> get props => [pendingWrites];
}
