import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/user_model.dart';

class RealtimeAuthRepository implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  @override
  Future<UserEntity?> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user != null) {
      return await _getUser(credential.user!.uid);
    }
    return null;
  }

  @override
  Future<UserEntity?> register(String name, String email, String password, UserRole role) async {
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
      
      await _dbRef.child('users').child(userId).set(newUser.toJson());
      return newUser;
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
      return await _getUser(user.uid);
    }
    return null;
  }

  Future<UserEntity?> _getUser(String uid) async {
    final snapshot = await _dbRef.child('users').child(uid).get();
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      return UserModel.fromJson(data);
    }
    return null;
  }

  @override
  Future<List<UserEntity>> getAllUsers() async {
    final snapshot = await _dbRef.child('users').get();
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      return data.values.map((v) => UserModel.fromJson(Map<String, dynamic>.from(v))).toList();
    }
    return [];
  }

  @override
  Future<void> deleteUser(String id) async {
    await _dbRef.child('users').child(id).remove();
  }

  @override
  Future<void> updateUserFavorites(String userId, List<String> favoriteIds) async {
    await _dbRef.child('users').child(userId).child('favoriteIds').set(favoriteIds);
  }
}
