import 'dart:async'; // أضف هذا الاستيراد
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/chat.dart';
import '../models/message.dart';
import '../services/firestore_service.dart';
import '../services/database_service.dart';

class ChatProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final DatabaseService _databaseService = DatabaseService();

  List<User> _allUsers = [];
  List<User> _searchResults = [];
  List<Chat> _chats = [];
  List<Message> _messages = [];
  bool _isLoading = false;


  StreamSubscription<List<User>>? _usersSubscription;
  StreamSubscription<List<Chat>>? _chatsSubscription;
  StreamSubscription<List<Message>>? _messagesSubscription;

  List<User> get allUsers => _allUsers;
  List<User> get searchResults => _searchResults;
  List<Chat> get chats => _chats;
  List<Message> get messages => _messages;
  bool get isLoading => _isLoading;

  @override
  void dispose() {
    _usersSubscription?.cancel();
    _chatsSubscription?.cancel();
    _messagesSubscription?.cancel();
    super.dispose();
  }

  User? getUserById(String userId) {
    try {
      return _allUsers.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  void startListeningToUsers() {
    _usersSubscription?.cancel();

    _usersSubscription = _firestoreService.getAllUsers().listen((users) {
      _allUsers = users;
      for (var user in users) {
        _databaseService.insertUser(user);
      }
      notifyListeners();
    });
  }

  void startListeningToUserChats(String userId) {
    _chatsSubscription?.cancel();

    _chatsSubscription =
        _firestoreService.getUserChats(userId).listen((chats) async {
      final List<Chat> updatedChats = [];

      for (var chat in chats) {
        final otherUserId = chat.participants.firstWhere((id) => id != userId);
        final otherUser = await _firestoreService.getUser(otherUserId);

        updatedChats.add(Chat(
          id: chat.id,
          participants: chat.participants,
          lastMessage: chat.lastMessage,
          updatedAt: chat.updatedAt,
          otherUser: otherUser,
        ));
      }

      _chats = updatedChats;

      for (var chat in _chats) {
        _databaseService.insertChat(chat);
      }

      notifyListeners();
    });
  }

  void startListeningToChatMessages(String chatId) {
    _messagesSubscription?.cancel();

    _messagesSubscription =
        _firestoreService.getChatMessages(chatId).listen((messages) {
      _messages = messages;
      for (var message in messages) {
        _databaseService.insertMessage(message);
      }
      notifyListeners();
    });
  }

  void stopListeningToMessages() {
    _messagesSubscription?.cancel();
    _messages = [];
    notifyListeners();
  }

  Future<String> createOrGetChat(
      String currentUserId, String otherUserId) async {
    return await _firestoreService.createOrGetChat(currentUserId, otherUserId);
  }

  Future<void> sendMessage(
      String chatId, String senderId, String senderName, String content) async {
    final message = Message(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      chatId: chatId,
      senderId: senderId,
      senderName: senderName,
      content: content,
      timestamp: DateTime.now(),
    );

    await _firestoreService.sendMessage(message);
    await _databaseService.insertMessage(message);
  }

  void searchUsers(String query) {
    if (query.isEmpty) {
      _searchResults = [];
    } else {
      _searchResults = _allUsers
          .where(
              (user) => user.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  Future<void> loadOfflineData(String userId) async {
    try {
      if (_isLoading) return; 
      _isLoading = true;
      notifyListeners();

      _allUsers = await _databaseService.getAllUsers();

      final offlineChats = await _databaseService.getUserChats(userId);
      final List<Chat> loadedChats = [];

      for (var chat in offlineChats) {
        final otherUserId = chat.participants.firstWhere((id) => id != userId);
        final otherUser = _allUsers.firstWhere(
          (user) => user.id == otherUserId,
          orElse: () => User(
            id: otherUserId,
            name: 'Unknown',
            email: '',
            lastSeen: DateTime.now(),
            createdAt: DateTime.now(),
          ),
        );

        loadedChats.add(Chat(
          id: chat.id,
          participants: chat.participants,
          lastMessage: chat.lastMessage,
          updatedAt: chat.updatedAt,
          otherUser: otherUser,
        ));
      }

      _chats = loadedChats;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadOfflineMessages(String chatId) async {
    try {
      _messages = await _databaseService.getChatMessages(chatId);
      notifyListeners();
    } catch (e) {}
  }
}






















// import 'package:flutter/material.dart';
// import '../models/user.dart';
// import '../models/chat.dart';
// import '../models/message.dart';
// import '../services/firestore_service.dart';
// import '../services/database_service.dart';

// class ChatProvider with ChangeNotifier {
//   final FirestoreService _firestoreService = FirestoreService();
//   final DatabaseService _databaseService = DatabaseService();

//   List<User> _allUsers = [];
//   List<User> _searchResults = [];
//   List<Chat> _chats = [];
//   List<Message> _messages = [];
//   bool _isLoading = false;
//   String _searchQuery = '';

//   List<User> get allUsers => _allUsers;
//   List<User> get searchResults => _searchResults;
//   List<Chat> get chats => _chats;
//   List<Message> get messages => _messages;
//   bool get isLoading => _isLoading;

//   User? getUserById(String userId) {
//     try {
//       return _allUsers.firstWhere((user) => user.id == userId);
//     } catch (e) {
//       return null;
//     }
//   }

//   void startListeningToUsers() {
//     _firestoreService.getAllUsers().listen((users) {
//       _allUsers = users;
//       for (var user in users) {
//         _databaseService.insertUser(user);
//       }
//       notifyListeners();
//     });
//   }

//   void startListeningToUserChats(String userId) {
//     _firestoreService.getUserChats(userId).listen((chats) async {
//       _chats = [];

//       for (var chat in chats) {
//         final otherUserId = chat.participants.firstWhere((id) => id != userId);
//         final otherUser = await _firestoreService.getUser(otherUserId);

//         _chats.add(Chat(
//           id: chat.id,
//           participants: chat.participants,
//           lastMessage: chat.lastMessage,
//           updatedAt: chat.updatedAt,
//           otherUser: otherUser,
//         ));
//       }

//       for (var chat in _chats) {
//         _databaseService.insertChat(chat);
//       }

//       notifyListeners();
//     });
//   }

//   void startListeningToChatMessages(String chatId) {
//     _firestoreService.getChatMessages(chatId).listen((messages) {
//       _messages = messages;
//       for (var message in messages) {
//         _databaseService.insertMessage(message);
//       }
//       notifyListeners();
//     });
//   }

//   Future<String> createOrGetChat(
//       String currentUserId, String otherUserId) async {
//     return await _firestoreService.createOrGetChat(currentUserId, otherUserId);
//   }

//   Future<void> sendMessage(
//       String chatId, String senderId, String senderName, String content) async {
//     final message = Message(
//       id: DateTime.now().millisecondsSinceEpoch.toString(),
//       chatId: chatId,
//       senderId: senderId,
//       senderName: senderName,
//       content: content,
//       timestamp: DateTime.now(),
//     );

//     await _firestoreService.sendMessage(message);
//     await _databaseService.insertMessage(message);
//   }

//   void searchUsers(String query) {
//     _searchQuery = query;
//     if (query.isEmpty) {
//       _searchResults = [];
//     } else {
//       _searchResults = _allUsers
//           .where(
//               (user) => user.name.toLowerCase().contains(query.toLowerCase()))
//           .toList();
//     }
//     notifyListeners();
//   }

//   Future<void> loadOfflineData(String userId) async {
//     try {
//       _isLoading = true;
//       notifyListeners();

//       _allUsers = await _databaseService.getAllUsers();

//       final offlineChats = await _databaseService.getUserChats(userId);
//       _chats = [];

//       for (var chat in offlineChats) {
//         final otherUserId = chat.participants.firstWhere((id) => id != userId);
//         final otherUser = _allUsers.firstWhere(
//           (user) => user.id == otherUserId,
//           orElse: () => User(
//             id: otherUserId,
//             name: 'Unknown',
//             email: '',
//             lastSeen: DateTime.now(),
//             createdAt: DateTime.now(),
//           ),
//         );

//         _chats.add(Chat(
//           id: chat.id,
//           participants: chat.participants,
//           lastMessage: chat.lastMessage,
//           updatedAt: chat.updatedAt,
//           otherUser: otherUser,
//         ));
//       }

//       _isLoading = false;
//       notifyListeners();
//     } catch (e) {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }

//   Future<void> loadOfflineMessages(String chatId) async {
//     try {
//       _messages = await _databaseService.getChatMessages(chatId);
//       notifyListeners();
//     } catch (e) {}
//   }
// }
