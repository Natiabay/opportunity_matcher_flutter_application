import '../entities/user_profile.dart';

abstract class ProfileRepository {
  Future<UserProfile?> getProfile(String uid);

  Stream<UserProfile?> watchProfile(String uid);

  Future<void> saveProfile(UserProfile profile);

  Future<String> uploadCv({
    required String uid,
    required String fileName,
    required List<int> bytes,
  });
}
