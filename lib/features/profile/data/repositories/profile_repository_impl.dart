// lib/features/profile/data/repositories/profile_repository_impl.dart

import 'package:injectable/injectable.dart';
import 'package:multiple_result/multiple_result.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../../../core/typedefs/result.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/update_profile.dart';
import '../datasources/profile_remote_data_source.dart';

import '../../domain/usecases/upload_profile_document.dart';

@Injectable(as: ProfileRepository)
class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDataSource _remote;

  @override
  ResultFuture<Profile> getProfile() async {
    try {
      return Success(await _remote.getProfile());
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultFuture<Profile> updateProfile(UpdateProfileParams params) async {
    try {
      return Success(await _remote.updateProfile(params));
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultFuture<void> deleteDocument(int documentId) async {
    try {
      await _remote.deleteDocument(documentId);
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  ResultFuture<void> uploadDocument(UploadDocumentParams params) async {
    try {
      await _remote.uploadDocument(params);
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}
