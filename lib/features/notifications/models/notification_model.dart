enum NotificationType { stream, team, bet, system }

class NotificationModel {
  final String? id;
  final String? title;
  final String? message;
  final NotificationType? type;
  final String? referenceId;
  final bool? isRead;
  final DateTime? createdAt;

  NotificationModel({
    this.id,
    this.title,
    this.message,
    this.type,
    this.referenceId,
    this.isRead,
    this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as String?,
      title: map['title'] as String?,
      message: map['message'] as String?,
      type: _parseType(map['type'] as String?),
      referenceId: map['referenceId'] as String?,
      isRead: map['isRead'] as bool?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
    );
  }

  static NotificationType? _parseType(String? type) {
    if (type == null) return null;
    switch (type) {
      case 'stream':
        return NotificationType.stream;
      case 'team':
        return NotificationType.team;
      case 'bet':
        return NotificationType.bet;
      case 'system':
        return NotificationType.system;
      default:
        return null;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type?.name,
      'referenceId': referenceId,
      'isRead': isRead ?? false,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }
}
