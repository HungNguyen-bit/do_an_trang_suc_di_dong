import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();

  Stream<User?> get user => _auth.authStateChanges();

  Future<User?> signIn(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return result.user;
    } catch (e) {
      print('Sign In Error: $e');
      return null;
    }
  }

  Future<User?> signUp(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      
      if (result.user != null) {
        await _firestoreService.createUserRecord(result.user!.uid, email, 'customer'); 
      }
      return result.user;
    } catch (e) {
      print('Sign Up Error: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    return await _auth.signOut();
  }

  Future<String> getUserRole() async {
    final user = _auth.currentUser;
    if (user != null) {
      final userDocSnapshot = await _firestoreService.getUserData(user.uid); 

      if (userDocSnapshot.exists) {
        final role = userDocSnapshot.get('role') as String?; 
        return role ?? 'customer';
      }
    }
    return 'guest';
  }
}