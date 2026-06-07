import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(
    firestore: FirebaseFirestore.instance,
    storage: FirebaseStorage.instance,
  );
});

final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return Stream.value(null);
  }

  final repository = ref.watch(profileRepositoryProvider);
  return repository.watchProfile(user.uid);
});

final profileCompleteProvider = Provider<bool>((ref) {
  return ref.watch(userProfileProvider).maybeWhen(
        data: (profile) => profile?.profileComplete ?? false,
        orElse: () => false,
      );
});

class ProfileController {
  ProfileController(this._repository);

  final ProfileRepository _repository;

  Future<void> saveProfile(UserProfile profile) {
    return _repository.saveProfile(profile);
  }

  Future<String> uploadCv({
    required String uid,
    required String fileName,
    required List<int> bytes,
  }) {
    return _repository.uploadCv(
      uid: uid,
      fileName: fileName,
      bytes: bytes,
    );
  }
}

final profileControllerProvider = Provider<ProfileController>((ref) {
  return ProfileController(ref.watch(profileRepositoryProvider));
});
