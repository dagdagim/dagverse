// lib/data/services/auth_service.dart
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class AuthService {
  // Lazily access FirebaseAuth to avoid touching Firebase on web when not configured.
  FirebaseAuth get _authInstance {
    if (kIsWeb && !FirebaseService.initialized) {
      throw StateError('Firebase not initialized for web.');
    }
    return FirebaseAuth.instance;
  }
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Stream<UserModel?> get user {
    if (kIsWeb && !FirebaseService.initialized) {
      // No Firebase on web; expose an empty stream.
      return const Stream<UserModel?>.empty();
    }
    return _authInstance.authStateChanges().map(_userFromFirebaseUser);
  }

  UserModel? _userFromFirebaseUser(User? user) {
    if (user == null) return null;
    
    return UserModel(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? user.email!.split('@')[0],
      photoURL: user.photoURL,
      createdAt: user.metadata.creationTime ?? DateTime.now(),
      lastSignIn: user.metadata.lastSignInTime ?? DateTime.now(),
      isEmailVerified: user.emailVerified,
    );
  }

  // Email & Password Sign Up
  Future<UserModel?> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      if (kIsWeb && !FirebaseService.initialized) {
        throw Exception('Sign up is unavailable on this web build (Firebase not configured).');
      }
      final UserCredential result = await _authInstance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update display name
      await result.user!.updateDisplayName(displayName);
      await result.user!.sendEmailVerification();

      // Save user to secure storage
      final user = _userFromFirebaseUser(result.user);
      await _saveUserToStorage(user!);

      return user;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Email & Password Sign In
  Future<UserModel?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      if (kIsWeb && !FirebaseService.initialized) {
        throw Exception('Sign in is unavailable on this web build (Firebase not configured).');
      }
      final UserCredential result = await _authInstance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = _userFromFirebaseUser(result.user);
      await _saveUserToStorage(user!);

      return user;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Google Sign In
  Future<UserModel?> signInWithGoogle() async {
    try {
      // Ensure the plugin is initialized; clientId/serverClientId can be provided via platform configs if needed.
      await _googleSignIn.initialize();

  GoogleSignInAccount? googleUser;
      if (_googleSignIn.supportsAuthenticate()) {
        // Platforms supporting the new authenticate() API
        googleUser = await _googleSignIn.authenticate();
      } else {
        // Fallback to lightweight attempt or existing session
        googleUser = await _googleSignIn.attemptLightweightAuthentication();
        // If still null, try the legacy sign-in if available on this platform
        googleUser ??= await _googleSignIn.authenticate();
  }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      if (kIsWeb && !FirebaseService.initialized) {
        throw Exception('Google sign-in is unavailable on this web build (Firebase not configured).');
      }
      final UserCredential result = 
          await _authInstance.signInWithCredential(credential);

      final user = _userFromFirebaseUser(result.user);
      await _saveUserToStorage(user!);

      return user;
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      if (!(kIsWeb && !FirebaseService.initialized)) {
        await _authInstance.signOut();
      }
      await _storage.delete(key: 'user');
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Reset Password
  Future<void> resetPassword(String email) async {
    try {
      if (kIsWeb && !FirebaseService.initialized) {
        throw Exception('Password reset is unavailable on this web build (Firebase not configured).');
      }
      await _authInstance.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Update Profile
  Future<void> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    try {
    final user = (kIsWeb && !FirebaseService.initialized)
      ? null
      : _authInstance.currentUser;
      if (user != null) {
        await user.updateDisplayName(displayName);
        if (photoURL != null) {
          await user.updatePhotoURL(photoURL);
        }
        
        // Update local storage
        final updatedUser = _userFromFirebaseUser(user);
        await _saveUserToStorage(updatedUser!);
      }
    } catch (e) {
      throw _handleAuthError(e);
    }
  }

  // Get Current User
  UserModel? getCurrentUser() {
  final user = (kIsWeb && !FirebaseService.initialized)
    ? null
    : _authInstance.currentUser;
    return _userFromFirebaseUser(user);
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final userJson = await _storage.read(key: 'user');
    return userJson != null;
  }

  // Get stored user
  Future<UserModel?> getStoredUser() async {
    final userJson = await _storage.read(key: 'user');
    if (userJson != null) {
      return UserModel.fromJson(json.decode(userJson));
    }
    return null;
  }

  // Save user to secure storage
  Future<void> _saveUserToStorage(UserModel user) async {
    await _storage.write(
      key: 'user',
      value: json.encode(user.toJson()),
    );
  }

  // Error handling
  String _handleAuthError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Invalid email address format.';
        case 'user-disabled':
          return 'This user account has been disabled.';
        case 'user-not-found':
          return 'No user found with this email address.';
        case 'wrong-password':
          return 'Incorrect password. Please try again.';
        case 'email-already-in-use':
          return 'An account already exists with this email address.';
        case 'weak-password':
          return 'Password is too weak. Please use a stronger password.';
        case 'operation-not-allowed':
          return 'Email/password accounts are not enabled.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection.';
        default:
          return 'An unexpected error occurred. Please try again.';
      }
    }
    return 'An unexpected error occurred. Please try again.';
  }

  // (Removed) hash helper previously used for demo; not required.
}