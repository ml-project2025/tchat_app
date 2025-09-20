import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/chat.dart';
import '../models/message.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // User operations
  Future<void> createUser(User user) async {
    try {
      await _firestore.collection('users').doc(user.id).set(user.toMap());
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  Future<User?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        return User.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  Future<void> updateUser(User user) async {
    try {
      await _firestore.collection('users').doc(user.id).update(user.toMap());
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  Future<void> updateUserOnlineStatus(String userId, bool isOnline) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isOnline': isOnline,
        'lastSeen': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update user online status: $e');
    }
  }

  Stream<List<User>> getAllUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return snapshot.docs
          .where((doc) => doc.data() != null)
          .map((doc) => User.fromMap(doc.data()!))
          .toList();
    });
  }

  Stream<List<User>> searchUsers(String query) {
    return _firestore
        .collection('users')
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThan: query + 'z')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .where((doc) => doc.data() != null)
          .map((doc) => User.fromMap(doc.data()!))
          .toList();
    });
  }

  Future<String> createOrGetChat(String userId1, String userId2) async {
    try {
      final chatId = _generateChatId(userId1, userId2);

      final chatDoc = await _firestore.collection('chats').doc(chatId).get();

      if (!chatDoc.exists) {
        final chat = Chat(
          id: chatId,
          participants: [userId1, userId2],
          updatedAt: DateTime.now(),
        );
        await _firestore.collection('chats').doc(chatId).set(chat.toMap());
      }

      return chatId;
    } catch (e) {
      throw Exception('Failed to create or get chat: $e');
    }
  }

  Stream<List<Chat>> getUserChats(String userId) {
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .where((doc) => doc.data() != null)
          .map((doc) => Chat.fromMap(doc.data()!))
          .toList();
    });
  }

  Future<void> sendMessage(Message message) async {
    try {
      final batch = _firestore.batch();

      final messageRef = _firestore
          .collection('chats')
          .doc(message.chatId)
          .collection('messages')
          .doc(message.id);
      batch.set(messageRef, message.toMap());

      final chatRef = _firestore.collection('chats').doc(message.chatId);
      batch.update(chatRef, {
        'lastMessage': message.toMap(),
        'updatedAt': message.timestamp.toIso8601String(),
      });

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  Stream<List<Message>> getChatMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .where((doc) => doc.data() != null)
          .map((doc) => Message.fromMap(doc.data()!))
          .toList();
    });
  }

  String _generateChatId(String userId1, String userId2) {
    final sortedIds = [userId1, userId2]..sort();
    return '${sortedIds[0]}_${sortedIds[1]}';
  }
}
