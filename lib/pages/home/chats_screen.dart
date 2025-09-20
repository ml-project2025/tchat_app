import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../repositories/auth_provider.dart';
import '../../repositories/chat_provider.dart';
import '../../constants/app_theme.dart';
import '../../widgets/chat_tile.dart';
import '../chat/chat_screen.dart';
import '../../models/user.dart';
import '../../models/chat.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('المحادثات'),
        backgroundColor: AppTheme.surfaceColor,
      ),
      body: Selector<AuthProvider, User?>(
        selector: (_, authProvider) => authProvider.user,
        builder: (context, user, child) {
          if (user == null) {
            return const Center(
              child: Text('يرجى تسجيل الدخول أولاً'),
            );
          }

          return Selector<ChatProvider, List<Chat>>(
            selector: (_, chatProvider) => chatProvider.chats,
            builder: (context, chats, child) {
              if (chats.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 80,
                        color: AppTheme.textSecondaryColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'لا توجد محادثات بعد',
                        style: TextStyle(
                          fontSize: 18,
                          color: AppTheme.textSecondaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'ابدأ محادثة جديدة من قائمة الأصدقاء',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppTheme.textSecondaryColor,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: chats.length,
                separatorBuilder: (context, index) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final chat = chats[index];
                  final otherUser = chat.otherUser ?? User(
                    id: '',
                    name: 'Unknown',
                    email: '',
                    lastSeen: DateTime.now(),
                    createdAt: DateTime.now(),
                  );

                  return Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ChatTile(
                      chat: chat,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              chatId: chat.id,
                              otherUser: otherUser,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}















// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../repositories/auth_provider.dart';
// import '../../repositories/chat_provider.dart';
// import '../../constants/app_theme.dart';
// import '../../widgets/chat_tile.dart';
// import '../chat/chat_screen.dart';
// import '../../models/user.dart';

// class ChatsScreen extends StatelessWidget {
//   const ChatsScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppTheme.backgroundColor,
//       appBar: AppBar(
//         title: const Text('المحادثات'),
//         backgroundColor: AppTheme.surfaceColor,
//       ),
//       body: Consumer2<AuthProvider, ChatProvider>(
//         builder: (context, authProvider, chatProvider, child) {
//           if (authProvider.user == null) {
//             return const Center(
//               child: Text('يرجى تسجيل الدخول أولاً'),
//             );
//           }

//           final chats = chatProvider.chats;

//           if (chats.isEmpty) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.chat_bubble_outline,
//                     size: 80,
//                     color: AppTheme.textSecondaryColor,
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     'لا توجد محادثات بعد',
//                     style: TextStyle(
//                       fontSize: 18,
//                       color: AppTheme.textSecondaryColor,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'ابدأ محادثة جديدة من قائمة الأصدقاء',
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: AppTheme.textSecondaryColor,
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           }

//           return ListView.separated(
//             padding: const EdgeInsets.all(16),
//             itemCount: chats.length,
//             separatorBuilder: (context, index) => const SizedBox(height: 8),
//             itemBuilder: (context, index) {
//               final chat = chats[index];
              
//               return Container(
//                 decoration: BoxDecoration(
//                   color: AppTheme.surfaceColor,
//                   borderRadius: BorderRadius.circular(12),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withValues(alpha: 0.05),
//                       blurRadius: 8,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: ChatTile(
//                   chat: chat,
//                   onTap: () {
//                     final otherUser = chat.otherUser ?? User(
//                       id: '',
//                       name: 'Unknown',
//                       email: '',
//                       lastSeen: DateTime.now(),
//                       createdAt: DateTime.now(),
//                     );
                    
//                     Navigator.of(context).push(
//                       MaterialPageRoute(
//                         builder: (_) => ChatScreen(
//                           chatId: chat.id,
//                           otherUser: otherUser,
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }