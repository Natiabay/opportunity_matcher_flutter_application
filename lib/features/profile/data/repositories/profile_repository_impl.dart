import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  @override
  Future<UserProfile?> getProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserProfile.fromFirestore(doc.data()!, uid: uid);
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return UserProfile.fromFirestore(doc.data()!, uid: uid);
    });
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    try {
      await _firestore.collection('users').doc(profile.uid).set(
            profile.toFirestore(),
            SetOptions(merge: true),
          );
    } on FirebaseException catch (error) {
      throw AppException(
        error.message ?? 'Failed to save profile.',
        code: error.code,
      );
    }
  }

  @override
  Future<String> uploadCv({
    required String uid,
    required String fileName,
    required List<int> bytes,
  }) async {
    try {
      final sanitizedName = fileName.replaceAll(RegExp(r'[^\w.\-]'), '_');
      final storageRef = _storage.ref().child('users/$uid/cv/$sanitizedName');

      await storageRef.putData(
        bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
        SettableMetadata(
          contentType: _contentTypeForFileName(sanitizedName),
        ),
      );

      final downloadUrl = await storageRef.getDownloadURL();

      await _firestore.collection('users').doc(uid).set(
        {
          'cvUrl': downloadUrl,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      return downloadUrl;
    } on FirebaseException catch (error) {
      throw AppException(
        error.message ?? 'Failed to upload CV.',
        code: error.code,
      );
    }
  }

  String _contentTypeForFileName(String fileName) {
    final lowerName = fileName.toLowerCase();
    if (lowerName.endsWith('.pdf')) return 'application/pdf';
    if (lowerName.endsWith('.doc')) return 'application/msword';
    if (lowerName.endsWith('.docx')) {
      return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
    }
    return 'application/octet-stream';
  }
}
