import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  UserModel? _userModel;

  UserModel? get user => _userModel;
  bool get isAuthenticated => _userModel != null;

  AuthService() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? user) async {
    if (user == null) {
      _userModel = null;
    } else {
      await _fetchUserModel(user.uid);
    }
    notifyListeners();
  }

  Future<void> _fetchUserModel(String uid) async {
    try {
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        _userModel = UserModel.fromFirestore(userDoc);
      }
    } catch (e) {
      _userModel = null;
    }
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
    String? subject,
  }) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      User? newUser = userCredential.user;

      if (newUser != null) {
        Map<String, dynamic> userData = {
          'uid': newUser.uid,
          'name': name,
          'email': email,
          'role': role,
          'createdAt': Timestamp.now(),
        };
        if (role == 'faculty' && subject != null) {
          userData['subject'] = subject;
        }
        await _firestore.collection('users').doc(newUser.uid).set(userData);
        return null;
      }
      return "An unknown error occurred.";
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<String?> changePassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null; // Success
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // New method to update user profile data
  Future<String?> updateUserProfile(String uid, String newName) async {
    try {
      await _firestore.collection('users').doc(uid).update({'name': newName});
      await _fetchUserModel(uid); // Refresh user data after update
      return null; // Success
    } catch (e) {
      return "Failed to update profile.";
    }
  }

  Future<String?> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).delete();
        await user.delete();
        return null;
      }
      return "No user is currently signed in.";
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return 'This is a sensitive operation. Please log out and log back in before deleting your account.';
      }
      return e.message;
    } catch (e) {
      return "An unexpected error occurred.";
    }
  }
}
