// lib/features/profile/domain/repositories/profile_repository.dart

import '../../../../core/typedefs/result.dart';
import '../entities/profile.dart';
import '../usecases/update_profile.dart';

import '../usecases/upload_profile_document.dart';

abstract class ProfileRepository {
  ResultFuture<Profile> getProfile();
  ResultFuture<Profile> updateProfile(UpdateProfileParams params);
  ResultFuture<void> deleteDocument(int documentId);
  ResultFuture<void> uploadDocument(UploadDocumentParams params);
}
