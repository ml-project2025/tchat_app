import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user.dart';
import 'firestore_service.dart';

class AuthService {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirestoreService _firestoreService = FirestoreService();

  Stream<firebase_auth.User?> get authStateChanges => _auth.authStateChanges();

  firebase_auth.User? get currentUser => _auth.currentUser;

  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (credential.user != null) {
        await _firestoreService.updateUserOnlineStatus(credential.user!.uid, true);
        return await _firestoreService.getUser(credential.user!.uid);
      }
      return null;
    } catch (e) {
      throw Exception('فشل تسجيل الدخول: $e');
    }
  }

  Future<User?> registerWithEmailAndPassword(String name, String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (credential.user != null) {
        final user = User(
          id: credential.user!.uid,
          name: name,
          email: email,
          lastSeen: DateTime.now(),
          createdAt: DateTime.now(),
          isOnline: true,
        );
        
        await _firestoreService.createUser(user);
        return user;
      }
      return null;
    } catch (e) {
      throw Exception('فشل إنشاء الحساب: $e');
    }
  }

  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = firebase_auth.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      
      if (userCredential.user != null) {
        final existingUser = await _firestoreService.getUser(userCredential.user!.uid);
        
        if (existingUser == null) {
          final user = User(
            id: userCredential.user!.uid,
            name: userCredential.user!.displayName ?? 'غير معروف',
            email: userCredential.user!.email ?? '',
            photoUrl: userCredential.user!.photoURL,
            lastSeen: DateTime.now(),
            createdAt: DateTime.now(),
            isOnline: true,
          );
          await _firestoreService.createUser(user);
          return user;
        } else {
          await _firestoreService.updateUserOnlineStatus(userCredential.user!.uid, true);
          return existingUser;
        }
      }
      return null;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw Exception('فشل تسجيل الدخول باستخدام جوجل: ${e.message}');
    } catch (e) {
      if (e.toString().contains("'int' is not a subtype of type 'String'")) {
        throw Exception('فشل تسجيل الدخول باستخدام جوجل: عدم تطابق نوع البيانات. يرجى المحاولة مرة أخرى أو الاتصال بالدعم.');
      }
      throw Exception('فشل تسجيل الدخول باستخدام جوجل: $e');
    }
  }

  Future<void> signOut() async {
    if (currentUser != null) {
      await _firestoreService.updateUserOnlineStatus(currentUser!.uid, false);
    }
    await _auth.signOut();
    await _googleSignIn.signOut();
  }
}