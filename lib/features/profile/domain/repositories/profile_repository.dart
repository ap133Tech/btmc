// lib/features/profile/domain/repositories/profile_repository.dart

import '../../../../core/typedefs/result.dart';
import '../entities/profile.dart';

abstract class ProfileRepository {
  ResultFuture<Profile> getProfile();
}
