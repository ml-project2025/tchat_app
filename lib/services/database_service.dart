import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/chat.dart';
import '../models/message.dart';

class DatabaseService {
  static Database? _database;

  static var instance;
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    String path = join(await getDatabasesPath(), 'chat_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        photoUrl TEXT,
        isOnline INTEGER NOT NULL DEFAULT 0,
        lastSeen TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE chats(
        id TEXT PRIMARY KEY,
        participants TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE messages(
        id TEXT PRIMARY KEY,
        chatId TEXT NOT NULL,
        senderId TEXT NOT NULL,
        senderName TEXT NOT NULL,
        content TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        isRead INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (chatId) REFERENCES chats (id)
      )
    ''');
  }

  Future<void> insertUser(User user) async {
    final db = await database;
    await db.insert(
      'users',
      {
        ...user.toMap(),
        'isOnline': user.isOnline ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final maps = await db.query('users');
    return maps.map((map) => User.fromMap({
      ...map,
      'isOnline': map['isOnline'] == 1,
    })).toList();
  }

  Future<void> insertChat(Chat chat) async {
    final db = await database;
    await db.insert(
      'chats',
      {
        'id': chat.id,
        'participants': chat.participants.join(','),
        'updatedAt': chat.updatedAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Chat>> getUserChats(String userId) async {
    final db = await database;
    final maps = await db.query(
      'chats',
      where: 'participants LIKE ?',
      whereArgs: ['%$userId%'],
      orderBy: 'updatedAt DESC',
    );
    
    return maps.map((map) => Chat(
      id: map['id'] as String,
      participants: (map['participants'] as String).split(','),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    )).toList();
  }

  // Message operations
  Future<void> insertMessage(Message message) async {
    final db = await database;
    await db.insert(
      'messages',
      {
        ...message.toMap(),
        'isRead': message.isRead ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Message>> getChatMessages(String chatId) async {
    final db = await database;
    final maps = await db.query(
      'messages',
      where: 'chatId = ?',
      whereArgs: [chatId],
      orderBy: 'timestamp DESC',
    );
    
    return maps.map((map) => Message.fromMap({
      ...map,
      'isRead': map['isRead'] == 1,
    })).toList();
  }
}