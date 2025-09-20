import 'user.dart';
import 'message.dart';

class Chat {
  final String id;
  final List<String> participants;
  final Message? lastMessage;
  final DateTime updatedAt;
  final User? otherUser;

  Chat({
    required this.id,
    required this.participants,
    this.lastMessage,
    required this.updatedAt,
    this.otherUser,
  });

  String getOtherParticipantId(String currentUserId) {
    return participants.firstWhere(
      (id) => id != currentUserId,
      orElse: () => '',
    );
  }

  factory Chat.fromMap(Map<String, dynamic> map) {
    return Chat(
      id: map['id'] ?? '',
      participants: List<String>.from(map['participants'] ?? []),
      lastMessage: map['lastMessage'] != null ? Message.fromMap(map['lastMessage']) : null,
      updatedAt: DateTime.parse(map['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'participants': participants,
      'lastMessage': lastMessage?.toMap(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}