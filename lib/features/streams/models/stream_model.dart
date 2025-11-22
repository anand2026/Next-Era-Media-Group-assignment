class StreamModel {
  final String? id;
  final String? title;
  final String? description;
  final String? thumbnailUrl;
  final String? videoUrl;
  final String? teamId;
  final String? teamName;
  final String? eventId;
  final bool? isLive;
  final int? viewerCount;
  final DateTime? scheduledTime;
  final DateTime? startedAt;
  final DateTime? createdAt;

  StreamModel({
    this.id,
    this.title,
    this.description,
    this.thumbnailUrl,
    this.videoUrl,
    this.teamId,
    this.teamName,
    this.eventId,
    this.isLive,
    this.viewerCount,
    this.scheduledTime,
    this.startedAt,
    this.createdAt,
  });

  factory StreamModel.fromMap(Map<String, dynamic> map) {
    return StreamModel(
      id: map['id'] as String?,
      title: map['title'] as String?,
      description: map['description'] as String?,
      thumbnailUrl: map['thumbnailUrl'] as String?,
      videoUrl: map['videoUrl'] as String?,
      teamId: map['teamId'] as String?,
      teamName: map['teamName'] as String?,
      eventId: map['eventId'] as String?,
      isLive: map['isLive'] as bool?,
      viewerCount: map['viewerCount'] as int?,
      scheduledTime: map['scheduledTime'] != null
          ? DateTime.tryParse(map['scheduledTime'].toString())
          : null,
      startedAt: map['startedAt'] != null
          ? DateTime.tryParse(map['startedAt'].toString())
          : null,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'thumbnailUrl': thumbnailUrl,
      'videoUrl': videoUrl,
      'teamId': teamId,
      'teamName': teamName,
      'eventId': eventId,
      'isLive': isLive ?? false,
      'viewerCount': viewerCount ?? 0,
      'scheduledTime': scheduledTime?.toIso8601String(),
      'startedAt': startedAt?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }
}

class ChatMessage {
  final String? id;
  final String? uid;
  final String? userName;
  final String? userPhoto;
  final String? text;
  final DateTime? createdAt;

  ChatMessage({
    this.id,
    this.uid,
    this.userName,
    this.userPhoto,
    this.text,
    this.createdAt,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as String?,
      uid: map['uid'] as String?,
      userName: map['userName'] as String?,
      userPhoto: map['userPhoto'] as String?,
      text: map['text'] as String?,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'uid': uid,
      'userName': userName,
      'userPhoto': userPhoto,
      'text': text,
      'createdAt': createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
    };
  }
}
