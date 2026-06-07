import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  Future<void> _ensureUserDocument(User user) async {
    final ref = _firestore.collection('users').doc(user.uid);
    final doc = await ref.get();
    if (!doc.exists) {
      await ref.set({
        'uid': user.uid,
        'email': user.email ?? '',
        'displayName': user.displayName,
        'photoUrl': user.photoURL,
        'profileComplete': false,
        'createdAt': FieldValue.serverTimestamp(),
        'stats': {'totalApplied': 0, 'totalSaved': 0, 'streakDays': 0},
      });
    } else {
      await ref.set({
        'email': user.email ?? '',
        if (user.displayName != null) 'displayName': user.displayName,
        if (user.photoURL != null) 'photoUrl': user.photoURL,
      }, SetOptions(merge: true));
    }
  }

  @override
  Stream<UserEntity?> authStateChanges() {
    return _firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      try {
        await _ensureUserDocument(user);
      } catch (_) {}
      return UserEntity.fromFirebaseUser(user);
    });
  }

  @override
  Future<UserEntity> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) throw AppException('Sign in failed.');
      await _ensureUserDocument(user);
      return UserEntity.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AppException(e.message ?? 'Sign in failed.', code: e.code);
    }
  }

  @override
  Future<UserEntity> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) throw AppException('Sign up failed.');
      if (displayName != null && displayName.trim().isNotEmpty) {
        await user.updateDisplayName(displayName.trim());
      }
      await _ensureUserDocument(user);
      await user.reload();
      return UserEntity.fromFirebaseUser(_firebaseAuth.currentUser ?? user);
    } on FirebaseAuthException catch (e) {
      throw AppException(e.message ?? 'Sign up failed.', code: e.code);
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([
      _firebaseAuth.signOut(),
      if (!kIsWeb) _googleSignIn.signOut(),
    ]);
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw AppException(e.message ?? 'Password reset failed.', code: e.code);
    }
  }

  bool _useGoogleRedirectOnWeb() {
    if (!kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
  }

  bool _shouldFallbackToRedirect(FirebaseAuthException e) {
    return e.code == 'auth/popup-blocked' ||
        e.code == 'auth/cancelled-popup-request' ||
        e.code == 'auth/operation-not-supported-in-this-environment';
  }

  @override
  Future<UserEntity?> completeWebGoogleRedirect() async {
    if (!kIsWeb) return null;
    try {
      final result = await _firebaseAuth.getRedirectResult();
      final user = result.user;
      if (user == null) return null;
      await _ensureUserDocument(user);
      return UserEntity.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AppException(e.message ?? 'Google sign in failed.', code: e.code);
    }
  }

  @override
  Future<UserEntity> googleSignIn() async {
    try {
      if (kIsWeb) {
        final provider = GoogleAuthProvider();
        provider.setCustomParameters({'prompt': 'select_account'});

        if (_useGoogleRedirectOnWeb()) {
          await _firebaseAuth.signInWithRedirect(provider);
          throw AppException('Redirecting…', code: 'auth/redirect-pending');
        }

        try {
          final credential = await _firebaseAuth.signInWithPopup(provider);
          final user = credential.user;
          if (user == null) throw AppException('Google sign in failed.');
          await _ensureUserDocument(user);
          return UserEntity.fromFirebaseUser(user);
        } on FirebaseAuthException catch (e) {
          if (_shouldFallbackToRedirect(e)) {
            await _firebaseAuth.signInWithRedirect(provider);
            throw AppException('Redirecting…', code: 'auth/redirect-pending');
          }
          rethrow;
        }
      }

      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw AppException('Google sign in cancelled.');

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) throw AppException('Google sign in failed.');
      await _ensureUserDocument(user);
      return UserEntity.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AppException(e.message ?? 'Google sign in failed.', code: e.code);
    }
  }
}
