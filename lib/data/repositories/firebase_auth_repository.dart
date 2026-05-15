import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<UserEntity?> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        return await _getUserFromFirestore(credential.user!.uid);
      }
    } catch (e) {
      print('Login Error: $e');
    }
    return null;
  }

  @override
  Future<UserEntity?> register(String name, String email, String password, UserRole role) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        final userId = credential.user!.uid;
        final newUser = UserModel(
          id: userId,
          name: name,
          email: email,
          role: role,
        );
        
        // Save to Firestore
        await _firestore.collection('users').doc(userId).set(newUser.toJson());
        return newUser;
      }
    } catch (e) {
      print('Register Error: $e');
    }
    return null;
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user != null) {
      return await _getUserFromFirestore(user.uid);
    }
    return null;
  }

  Future<UserEntity?> _getUserFromFirestore(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromJson(doc.data()!);
    }
    return null;
  }

  @override
  Future<List<UserEntity>> getAllUsers() async {
    final snapshot = await _firestore.collection('users').get();
    return snapshot.docs.map((doc) => UserModel.fromJson(doc.data())).toList();
  }

  @override
  Future<void> deleteUser(String uid) async {
    await _firestore.collection('users').doc(uid).delete();
    // Note: Deleting from Auth requires user to be logged in or admin SDK
  }

  @override
  Future<void> updateUserFavorites(String userId, List<String> favoriteIds) async {
    await _firestore.collection('users').doc(userId).update({
      'favoriteIds': favoriteIds,
    });
  }
}
